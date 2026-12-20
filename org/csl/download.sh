#!/usr/bin/env bash
# Download the CSL styles and Chinese locale used by oc-csl.
# Optional: export https_proxy=http://127.0.0.1:7890 before running.
set -euo pipefail

cd "$(dirname "$0")"

styles_url="https://raw.githubusercontent.com/citation-style-language/styles/master"
locales_url="https://raw.githubusercontent.com/citation-style-language/locales/master"

curl -fLO "$styles_url/ieee.csl"
curl -fLO "$styles_url/china-national-standard-gb-t-7714-2015-numeric.csl"
curl -fLO "$locales_url/locales-zh-CN.xml"
