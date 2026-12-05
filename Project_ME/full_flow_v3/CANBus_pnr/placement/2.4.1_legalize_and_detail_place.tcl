# ==============================================================================
# Placement Step 2.4.1: Legalization & Detailed Placement
# (Covers: Step 4 Legalization & Step 5 Detailed Placement)
# ==============================================================================
# Muc tieu:
#   - Loai bo hoan toan overlap, can chinh cell vao dung Row & CoreSite grid.
#   - Sap xep/hoan doi cell cuc bo de giam wirelength va congestion.
# ==============================================================================

place_detail
check_place reports/place_2.4_legal_check.rpt

catch {gui_fit}
write_db outputs/place_2.4.1_detail.invs
puts "INFO: Hoan tat Step 2.4.1 (Legalization & Detailed Placement - place_detail)."
