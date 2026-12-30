package flagd

import (
	"sync"
	"testing"
)

// /change writes two files in a row: the second write starts listening as soon
// as the first is released, which can be while the signal is still running.
func TestListenerAddedDuringSignalIsKept(t *testing.T) {
	t.Cleanup(signalFlagUpdateListeners)

	var first, second sync.WaitGroup
	first.Add(1)
	addFlagUpdateListener(&first)
	// more listeners after the first keep the signal busy once it is released
	for range 100_000 {
		other := &sync.WaitGroup{}
		other.Add(1)
		addFlagUpdateListener(other)
	}

	added := make(chan struct{})
	go func() {
		defer close(added)
		first.Wait()
		second.Add(1)
		addFlagUpdateListener(&second)
	}()

	signalFlagUpdateListeners()
	<-added

	listenersLock.Lock()
	defer listenersLock.Unlock()
	if len(changeFlagUpdateListeners) != 1 || changeFlagUpdateListeners[0] != &second {
		t.Fatalf("the listener added during the signal was lost, %d listeners left", len(changeFlagUpdateListeners))
	}
}
