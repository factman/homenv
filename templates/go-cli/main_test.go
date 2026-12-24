package main

import "testing"

func TestGreet(t *testing.T) {
	if got := greet("homenv"); got != "Hello, homenv!" {
		t.Fatalf("got %q", got)
	}
}
