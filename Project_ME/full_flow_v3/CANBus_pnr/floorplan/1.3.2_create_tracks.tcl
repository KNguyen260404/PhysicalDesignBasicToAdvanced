# ==============================================================================
# Floorplan Step 1.3.2: Create / Inspect Routing Tracks
# ==============================================================================
# Luu y:
#   - Khi init_design / create_floorplan voi LEF gsclib045, Innovus da tao san
#     routing tracks cho Metal1..Metal11. Neu thieu co the goi add_tracks.
# ==============================================================================

set n_tracks [llength [get_db track_patterns]]
if {$n_tracks == 0} {
    puts "INFO: Chua co routing tracks, dang goi add_tracks..."
    add_tracks
    set n_tracks [llength [get_db track_patterns]]
}
puts "INFO: Tong so track_patterns trong design = $n_tracks"
foreach tr [get_db track_patterns] {
    puts [format "  Layer %-7s | Dir=%-10s | Step=%.3f um | Count=%s" \
        [get_db $tr .layers.name] [get_db $tr .direction] [get_db $tr .step] [get_db $tr .num_tracks]]
}
puts "INFO: Hoan tat Step 1.3.2 (Inspect Routing Tracks)."
