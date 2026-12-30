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
	// /change writes only these two, the second paired with changing-flag's variant;
	// RestoreChangingFlag relies on that.
	ChangingFlagFile        = "rawflags/changing-flag.json"
	MetadataChangeFlagFile  = "rawflags/selector-metadata-change-flags.json"
	ChangingFlagKey         = "changing-flag"
	BaselineChangingVariant = "foo"
	toggledChangingVariant  = "bar"
)

var (
	fileLock                  sync.Mutex // lock for file operations
	changeLock                sync.Mutex // lock for change requests (so that multiple requests don't overlap)
	listenersLock             sync.Mutex // lock for changeFlagUpdateListeners
	watcher                   *fsnotify.Watcher
	changeFlagUpdateListeners []*sync.WaitGroup
)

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

// RestoreChangingFlag flips changing-flag, and the metadata change fixture paired
// with it, back to their shipped state and reports whether it had to. The file is
// read, not remembered, so a restarted launchpad in a dirty container still
// restores; this is sound because writes wait for flagd to serve them.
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

// writeChangingVariant returns once flagd serves the new variant, not just once
// our watcher has regenerated the merged file.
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

// writeMetadataChangeVariant sets the metadata change fixture to the state paired
// with changing-flag's variant, so restoring changing-flag restores it too.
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
	addFlagUpdateListener(&flagUpdateWait)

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

func addFlagUpdateListener(listener *sync.WaitGroup) {
	listenersLock.Lock()
	defer listenersLock.Unlock()

	changeFlagUpdateListeners = append(changeFlagUpdateListeners, listener)
}

// signalFlagUpdateListeners releases everyone waiting for a flag update. The
// list is taken over before anyone is released, so that a listener added by a
// released writer's next write is kept for the next signal.
func signalFlagUpdateListeners() {
	listenersLock.Lock()
	listeners := changeFlagUpdateListeners
	changeFlagUpdateListeners = nil
	listenersLock.Unlock()

	for _, v := range listeners {
		v.Done()
	}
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
	listenersLock.Lock()
	changeFlagUpdateListeners = nil
	listenersLock.Unlock()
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
						continue
					}
					if strings.HasSuffix(event.Name, "changing-flag.json") || strings.HasSuffix(event.Name, "metadata-change-flags.json") {
						signalFlagUpdateListeners()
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
