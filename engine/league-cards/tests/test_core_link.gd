extends GutTest
## The shared addon reaches this game through addons/lillo_core, with the pieces only it uses.


func test_the_shared_stat_chart_is_available() -> void:
	var chart := LilloStatChart.build([{"label": "POTENCIA", "mine": 3.0, "rival": 2.0}],
		[{"name": "A", "colour": Color.GOLD}, {"name": "B", "colour": Color.RED}], 6.0, ThemeDB.fallback_font, Color.GREEN)
	assert_true(chart is Control)
	chart.free()
