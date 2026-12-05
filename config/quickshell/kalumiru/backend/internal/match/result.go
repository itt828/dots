package match

type Result struct {
	Kind          string   `json:"kind"`
	Title         string   `json:"title"`
	Subtitle      string   `json:"subtitle"`
	Value         string   `json:"value"`
	DesktopID     string   `json:"desktop_id,omitempty"`
	Icon          string   `json:"icon,omitempty"`
	Preview       string   `json:"preview,omitempty"`
	MIME          string   `json:"mime,omitempty"`
	SearchAliases []string `json:"-"`
}
