package match

import (
	"encoding/json"
	"math"
	"os"
	"testing"
)

func TestFuzzyCompatibility(t *testing.T) {
	// Scores captured from the previous Python implementation before removing it.
	data, err := os.ReadFile("testdata/fuzzy.json")
	if err != nil {
		t.Fatal(err)
	}
	var cases []struct {
		Text, Query string
		Score       *float64
	}
	if err = json.Unmarshal(data, &cases); err != nil {
		t.Fatal(err)
	}
	for _, test := range cases {
		score, matched := FuzzyScore(test.Text, test.Query)
		if (test.Score != nil) != matched || matched && math.Abs(score-*test.Score) > 1e-9 {
			t.Errorf("%q / %q: score=%v matched=%v expected=%v", test.Text, test.Query, score, matched, test.Score)
		}
	}
}
