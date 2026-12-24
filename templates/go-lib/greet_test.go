package greet

import "testing"

func TestGreet(t *testing.T) {
	if got := Greet("homenv"); got != "Hello, homenv!" {
		t.Fatalf("got %q", got)
	}
}
