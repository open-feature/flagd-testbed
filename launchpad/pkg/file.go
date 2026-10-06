package flagd

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"os"
	"strings"
	"sync"
	"time"

	"github.com/fsnotify/fsnotify"
)

type FlagConfig struct {
	Flags map[string]struct {
		State          string            `json:"state"`
		Variants       map[string]string `json:"variants"`
		DefaultVariant string            `json:"defaultVariant"`
	} `json:"flags"`
}

const (
	// ChangingFlagFile and MetadataChangeFlagFile are the only flag definitions
	// the launchpad ever writes to, and /change keeps the second paired with
	// changing-flag's variant. Keeping that true is what lets the baseline be
	// restored without a pristine copy of the definitions - see
	// RestoreChangingFlag.
	ChangingFlagFile       = "rawflags/changing-flag.json"
	MetadataChangeFlagFile = "rawflags/selector-metadata-change-flags.json"
	// ChangingFlagKey is the flag /change toggles.
	ChangingFlagKey = "changing-flag"
	// BaselineChangingVariant is the defaultVariant changing-flag ships with.
	BaselineChangingVariant = "foo"
	// toggledChangingVariant is the other half of the toggle.
	toggledChangingVariant = "bar"
)

var (
	fileLock                  sync.Mutex // lock for file operations
	changeLock                sync.Mutex // lock for change requests (so that multiple requests don't overlap)
	watcher                   *fsnotify.Watcher
	changeFlagUpdateListeners []*sync.WaitGroup
)

// ToggleChangingFlag flips changing-flag to its other variant and reports the
// one now in force.
func ToggleChangingFlag() (string, error) {
	changeLock.Lock()
	defer changeLock.Unlock()

	current, err := readChangingVariant()
	if err != nil {
		return "", err
	}

	next := BaselineChangingVariant
	if current == BaselineChangingVariant {
		next = toggledChangingVariant
	}

	return next, writeChangingVariant(next)
}

// RestoreChangingFlag puts changing-flag, and the metadata change fixture paired
// with it, back to what they ship with and reports whether it had to write
// anything.
//
// /change is the only endpoint that mutates a flag definition, and it mutates
// one toggle with exactly two states, so the shipped baseline is
// recoverable by flipping the toggle back rather than by restoring from a
// pristine copy of the definitions - which the image does not carry, because
// /change overwrites its own source in the container's writable layer.
//
// The current variant is read rather than remembered on purpose. A launchpad
// that restarts inside a container whose writable layer already holds "bar"
// would believe a remembered flag, and go on serving "bar" while reporting a
// restored baseline. Reading it is also what makes the common case free: most
// scenarios never call /change, so most restores write nothing at all.
//
// Reading it is only sound because every write waits for flagd to serve what it
// wrote - see writeChangingVariant. Without that, a file already reading "foo"
// could not be told apart from a flagd that has not caught up with it yet.
func RestoreChangingFlag() (bool, error) {
	changeLock.Lock()
	defer changeLock.Unlock()

	current, err := readChangingVariant()
	if err != nil {
		return false, err
	}
	if current == BaselineChangingVariant {
		return false, nil
	}

	return true, writeChangingVariant(BaselineChangingVariant)
}

// readChangingVariant reports the defaultVariant currently written to
// changing-flag's definition.
func readChangingVariant() (string, error) {
	data, err := os.ReadFile(ChangingFlagFile)
	if err != nil {
		return "", err
	}

	var config FlagConfig
	if err := json.Unmarshal(data, &config); err != nil {
		return "", err
	}

	flag, exists := config.Flags[ChangingFlagKey]
	if !exists {
		return "", errors.New("changing-flag not found in configuration")
	}
	return flag.DefaultVariant, nil
}

// writeChangingVariant sets changing-flag's defaultVariant and does not return
// until flagd serves it.
//
// Two watchers stand between the write and the served value: ours, which
// regenerates the merged flag file, and flagd's, which re-reads it. Waiting on
// ours alone used to be the whole of this function, and it is not enough -
// measured against v0.16.0, flagd serves the new variant around 500ms after
// /change has reported success.
//
// Waiting for both is what lets the current file content be read as the state
// flagd is in, which is the invariant RestoreChangingFlag depends on: if the
// file says "foo", flagd is serving "foo", so there is nothing to restore.
func writeChangingVariant(variant string) error {
	// Read the existing file
	data, err := os.ReadFile(ChangingFlagFile)
	if err != nil {
		return err
	}

	// Parse the JSON into the FlagConfig struct
	var config FlagConfig
	if err := json.Unmarshal(data, &config); err != nil {
		return err
	}

	// Find the "changing-flag" and set the default variant
	flag, exists := config.Flags[ChangingFlagKey]
	if !exists {
		return errors.New("changing-flag not found in configuration")
	}
	flag.DefaultVariant = variant

	// Save the updated flag back to the configuration
	config.Flags[ChangingFlagKey] = flag
	// Serialize the updated configuration back to JSON
	updatedData, err := json.MarshalIndent(config, "", "  ")
	if err != nil {
		return err
	}

	if err := writeAndWaitForUpdate(ChangingFlagFile, updatedData); err != nil {
		return err
	}
	if err := writeMetadataChangeVariant(variant); err != nil {
		return err
	}

	return awaitVariantInFlagd(variant)
}

// writeMetadataChangeVariant puts the metadata change fixture in the state that
// pairs with changing-flag's variant: on the toggled variant the flag set
// "version" and metadata-change-modified-flag are changed, on the baseline they
// are as shipped. The overriding and inheriting flags are never touched.
//
// Pairing it with the variant, rather than flipping it on its own, is what lets
// RestoreChangingFlag restore both files by reading changing-flag alone.
func writeMetadataChangeVariant(variant string) error {
	data, err := os.ReadFile(MetadataChangeFlagFile)
	if err != nil {
		return err
	}

	var config map[string]interface{}
	if err := json.Unmarshal(data, &config); err != nil {
		return err
	}

	setMetadata, ok := config["metadata"].(map[string]interface{})
	if !ok {
		return errors.New("flag set metadata not found in configuration")
	}
	flags, ok := config["flags"].(map[string]interface{})
	if !ok {
		return errors.New("flags not found in configuration")
	}
	modifiedFlag, ok := flags["metadata-change-modified-flag"].(map[string]interface{})
	if !ok {
		return errors.New("metadata-change-modified-flag not found in configuration")
	}
	modifiedFlagMetadata, ok := modifiedFlag["metadata"].(map[string]interface{})
	if !ok {
		return errors.New("metadata-change-modified-flag metadata not found in configuration")
	}

	if variant == toggledChangingVariant {
		setMetadata["version"] = "2"
		modifiedFlag["defaultVariant"] = "bar"
		modifiedFlagMetadata["version"] = "11"
	} else {
		setMetadata["version"] = "1"
		modifiedFlag["defaultVariant"] = "foo"
		modifiedFlagMetadata["version"] = "10"
	}

	updatedData, err := json.MarshalIndent(config, "", "  ")
	if err != nil {
		return err
	}

	return writeAndWaitForUpdate(MetadataChangeFlagFile, updatedData)
}

// writeAndWaitForUpdate writes the file and blocks until our file watcher has
// regenerated the merged flag file from it.
func writeAndWaitForUpdate(configFile string, updatedData []byte) error {
	// the file watcher should be triggered instantly. If not, we add a timeout to prevent a hanging test
	ctx, cancel := context.WithTimeout(context.Background(), time.Duration(DefaultRestartTimeout)*time.Second)
	defer cancel()

	// wait for the filewatcher to register an update and write the new json file
	flagUpdateWait := sync.WaitGroup{}
	flagUpdateWait.Add(1)
	changeFlagUpdateListeners = append(changeFlagUpdateListeners, &flagUpdateWait)

	fmt.Println("Waiting for flag update...")

	go func() {
		flagUpdateWait.Wait()
		cancel()
	}()

	fileLock.Lock()
	if err := atomicWriteFile(configFile, updatedData); err != nil {
		fileLock.Unlock()
		return err
	}
	fileLock.Unlock()

	<-ctx.Done()
	if errors.Is(ctx.Err(), context.DeadlineExceeded) {
		return fmt.Errorf("flags were not updated in time: %v", ctx.Err())
	}
	return nil
}

func RestartFileWatcher() error {
	fileLock.Lock()
	// grab old watcher while holding lock
	oldWatcher := watcher

	// create new watcher
	var err error
	watcher, err = fsnotify.NewWatcher()
	if err != nil {
		fileLock.Unlock()
		return fmt.Errorf("failed to create file watcher: %v", err)
	}
	changeFlagUpdateListeners = []*sync.WaitGroup{}
	fileLock.Unlock()

	if oldWatcher != nil {
		oldWatcher.Close()
	}

	go func() {
		defer watcher.Close()
		for {
			select {
			case event, ok := <-watcher.Events:
				if !ok {
					return
				}
				if event.Op&(fsnotify.Create|fsnotify.Write|fsnotify.Remove) != 0 {
					fmt.Printf("%v config changed, regenerating JSON...\n", event.Name)
					if err := CombineJSONFiles(InputDir); err != nil {
						fmt.Printf("Error combining JSON files: %v\n", err)
						return
					}
					if strings.HasSuffix(event.Name, "changing-flag.json") || strings.HasSuffix(event.Name, "metadata-change-flags.json") {
						for _, v := range changeFlagUpdateListeners {
							v.Done()
						}
						changeFlagUpdateListeners = nil
					}
				}
			case err, ok := <-watcher.Errors:
				if !ok {
					return
				}
				fmt.Printf("File watcher error: %v\n", err)
			}
		}
	}()

	if err := watcher.Add("./rawflags"); err != nil {
		return fmt.Errorf("failed to watch input directory: %v", err)
	}

	fmt.Println("File watcher started.")
	return nil
}
