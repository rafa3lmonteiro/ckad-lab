#!/usr/bin/env bash
. "$LAB_ROOT/lib/common.sh"
set -e
new_ns NS
setvar PV "$(pick data safari earth vault archive)-pv-$(rstr 3)"
setvar PVC "$(pick data safari earth vault archive)-pvc-$(rstr 3)"
setvar APP "$(rapp)-$(rstr 3)"
setvar CAP "$(pick 1Gi 2Gi 3Gi 5Gi)"
case $CAP in 1Gi) R=500Mi;; 2Gi) R=1Gi;; 3Gi) R=2Gi;; 5Gi) R=3Gi;; esac
setvar REQ "$R"
setvar MODE "$(pick ReadWriteOnce ReadWriteMany)"
setvar HOSTPATH "/tmp/ckad-lab/$(rstr 6)"
setvar MOUNT "/$(pick data srv var/data opt/storage)"
course
