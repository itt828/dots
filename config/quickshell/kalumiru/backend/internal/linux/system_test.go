package linux

import (
	"bytes"
	"encoding/json"
	"testing"
)

func TestLinuxMetrics(t *testing.T) {
	cpu, err := cpuMetric("2.00 1.00 0.50 1/10 123", 8)
	if err != nil || cpu.Usage != .25 || cpu.Label != "2.00" {
		t.Fatalf("cpu: %+v, %v", cpu, err)
	}
	for _, bad := range []string{"", "broken", "NaN", "-1", "+Inf"} {
		if _, err := cpuMetric(bad, 4); err == nil {
			t.Errorf("accepted invalid load %q", bad)
		}
	}
	mem, err := memoryMetric("MemTotal: 1000 kB\nMemFree: 100 kB\nMemAvailable: 400 kB\nCached: 300 kB\n")
	if err != nil || mem.Usage != .6 || mem.Label != "60%" {
		t.Fatalf("memory: %+v, %v", mem, err)
	}
	for _, bad := range []string{"", "MemTotal: 0\nMemAvailable: 0", "MemTotal: 100", "MemTotal: 100\nMemAvailable: 200"} {
		if _, err := memoryMetric(bad); err == nil {
			t.Errorf("accepted invalid meminfo %q", bad)
		}
	}
}

func TestBacklightParsing(t *testing.T) {
	value, err := parseBacklight("intel_backlight,backlight,25,25%,100\n")
	if err != nil || value.Current != 25 || value.Maximum != 100 || value.Brightness != .25 {
		t.Fatalf("%+v, %v", value, err)
	}
	for _, bad := range []string{"", "kbd,leds,1,0%,0", "kbd,leds,-1,0%,2", "kbd,leds,3,0%,2"} {
		if _, err := parseBacklight(bad); err == nil {
			t.Errorf("accepted %q", bad)
		}
	}
}

func TestAudioProfiles(t *testing.T) {
	var out bytes.Buffer
	err := writeAudioProfile(&out, []byte(`[{"name":"alsa_card.test","active_profile":"HiFi (Speaker)","profiles":{"HiFi (Headphones)":{},"HiFi (Speaker)":{}}}]`))
	if err != nil {
		t.Fatal(err)
	}
	var result map[string]string
	if err = json.Unmarshal(out.Bytes(), &result); err != nil {
		t.Fatal(err)
	}
	if result["card"] != "alsa_card.test" || result["headphones"] != "HiFi (Headphones)" || result["speaker"] != "HiFi (Speaker)" {
		t.Fatalf("%v", result)
	}
}

// Execute the test binary as a fake niri to inspect actual argv across the OS boundary.
