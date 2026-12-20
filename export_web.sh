#!/bin/sh
set -eu
mkdir -p ../web
godot --headless --import
godot --headless --export-release Web ../web/index.html
cp art/prison.png ../web/index.png
sed -i 's|</head>|<style>body,canvas{touch-action:none;overscroll-behavior:none}#status-splash{object-fit:cover!important}#turn{display:none} @media(orientation:portrait){#turn{display:grid;place-items:center;position:fixed;inset:0;background:#071722ed;color:#ffdf99;font:600 18px sans-serif;z-index:90;text-align:center;pointer-events:none}}</style></head>|;s|</body>|<div id="turn">ABYSS RING<br><br>گوشی را افقی بگیر<br>Rotate to landscape</div></body>|' ../web/index.html
touch ../web/.nojekyll
