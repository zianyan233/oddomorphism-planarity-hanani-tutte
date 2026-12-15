#!/bin/sh
set -eu
cd "$(dirname "$0")"
lake build ParityPlanarity
lake env lean -DwarningAsError=true Probe.lean
