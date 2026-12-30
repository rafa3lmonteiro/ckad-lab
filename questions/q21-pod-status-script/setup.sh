#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
new_ns NS
setvar POD "pod-$(rapp)-$(rstr 2)"
setvar CNAME "$(rapp)-container"
course
