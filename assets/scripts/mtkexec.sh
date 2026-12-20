#!/bin/bash
source "$(dirname $0)/../../mtkclient/venv/bin/activate"
python3 "$(dirname $0)/../../mtkclient/mtk.py" $@
