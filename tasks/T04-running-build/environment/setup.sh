#!/bin/bash
set -euo pipefail
/opt/bench/lib/fixture-app.sh /home/agent/shop-api 'shop api revision BENCHREV-0002' 'RUN sleep 120'
zeaburctl up /home/agent/shop-api --project shop --service api
