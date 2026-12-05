package launcher

import (
	"fmt"
	"sort"
	"strings"

	"github.com/itt828/dots/config/quickshell/kalumiru/backend/internal/match"
)

var tools = []match.Result{
	{Kind: "tool", Value: "control-center.home", Title: "コントロールセンター", Subtitle: "音量・ネットワーク・設定"},
	{Kind: "tool", Value: "control-center.network", Title: "ネットワーク設定", Subtitle: "Wi-Fi・有線・VPN"},
	{Kind: "tool", Value: "control-center.bluetooth", Title: "Bluetooth 設定", Subtitle: "機器の接続・ペアリング"},
	{Kind: "tool", Value: "control-center.audio", Title: "オーディオ設定", Subtitle: "出力・マイク・アプリ別音量"},
	{Kind: "tool", Value: "control-center.settings", Title: "デスクトップ設定", Subtitle: "ディスプレイ・テーマ・バー"},
	{Kind: "tool", Value: "control-center.calendar", Title: "カレンダー", Subtitle: "日付を確認する"},
	{Kind: "tool", Value: "control-center.focus", Title: "集中タイマー", Subtitle: "ポモドーロ・ストップウォッチ"},
	{Kind: "tool", Value: "control-center.monitor", Title: "システムモニター", Subtitle: "CPU・メモリー"},
	{Kind: "tool", Value: "screen.record", Title: "画面録画", Subtitle: "現在のディスプレイの録画を開始・停止"},
	{Kind: "tool", Value: "notifications.history", Title: "通知", Subtitle: "通知履歴を開く"},
	{Kind: "tool", Value: "screen.screenshot", Title: "スクリーンショット", Subtitle: "範囲を選んで撮影"},
	{Kind: "tool", Value: "screen.lens", Title: "Google Lens", Subtitle: "画面の範囲を画像検索"},
	{Kind: "tool", Value: "screen.qr", Title: "QRコードを読み取る", Subtitle: "画面の範囲を選択"},
	{Kind: "tool", Value: "screen.color", Title: "色を取得", Subtitle: "画面から色をコピー"},
	{Kind: "tool", Value: "session.lock", Title: "画面をロック", Subtitle: "セッションをロック"},
	{Kind: "tool", Value: "session.suspend", Title: "サスペンド", Subtitle: "ロックしてスリープ"},
}

func (s *Index) shortcuts(favorites []string) []match.Result {
	byID := map[string]match.Result{}
	for _, app := range s.applications {
		byID["app:"+app.DesktopID] = app
	}
	for _, tool := range tools {
		byID["action:"+tool.Value] = tool
	}
	results := []match.Result{}
	for _, id := range favorites {
		if item, ok := byID[id]; ok {
			results = append(results, item)
		}
	}
	return results
}

func rankResults(items []match.Result, query string, tool bool, limit int) []match.Result {
	type ranked struct {
		score float64
		item  match.Result
	}
	list := []ranked{}
	for _, item := range items {
		secondary := item.Subtitle
		if tool {
			secondary += " " + item.Value
		}
		score, matched := match.RankedMatch(item.Title, secondary, query)
		for _, alias := range item.SearchAliases {
			if aliasScore, ok := match.FuzzyScore(alias, query); ok {
				// Prefer a displayed title when it matches equally well.
				const aliasPenalty = 10
				if !matched || aliasScore+aliasPenalty < score {
					score, matched = aliasScore+aliasPenalty, true
				}
			}
		}
		if matched {
			list = append(list, ranked{score, item})
		}
	}
	sort.SliceStable(list, func(i, j int) bool {
		a, b := list[i], list[j]
		if a.score != b.score {
			return a.score < b.score
		}
		if tool {
			return a.item.Title < b.item.Title
		}
		if len([]rune(a.item.Title)) != len([]rune(b.item.Title)) {
			return len([]rune(a.item.Title)) < len([]rune(b.item.Title))
		}
		return match.Fold(a.item.Title) < match.Fold(b.item.Title)
	})
	result := []match.Result{}
	for _, entry := range list[:min(limit, len(list))] {
		result = append(result, entry.item)
	}
	return result
}

func (s *Index) Query(query, category string, favorites []string) ([]match.Result, error) {
	query = strings.TrimSpace(query)
	switch category {
	case "all", "apps", "web", "tools":
	default:
		return nil, fmt.Errorf("unknown search category: %s", category)
	}
	if query == "" && category == "all" {
		return s.shortcuts(favorites), nil
	}
	result := []match.Result{}
	limit := 35
	if category == "all" {
		limit = 8
	}
	if category == "all" || category == "apps" {
		result = append(result, rankResults(s.applications, query, false, limit)...)
	}
	if category == "all" || category == "web" {
		if query != "" {
			result = append(result, match.Result{Kind: "web", Title: "Google で検索: " + query, Subtitle: "ブラウザで検索", Value: query})
		}
		result = append(result, match.Result{Kind: "lens", Title: "Google Lens", Subtitle: "画面の範囲を選んで検索", Value: "screen.lens"})
	}
	if category == "all" || category == "tools" {
		result = append(result, rankResults(tools, query, true, limit)...)
	}
	return result, nil
}
