# Read by dmgbuild, see scripts/make-dmg.sh.
format = "UDZO"
files = ["build/Spatiality.app"]
symlinks = {"Applications": "/Applications"}
background = "Resources/DiskImage/background.tiff"
window_rect = ((200, 200), (600, 400))
icon_size = 128
icon_locations = {"Spatiality.app": (150, 190), "Applications": (450, 190)}
