#!/usr/bin/env bash
# Boundary detection and validation for bin/logslice.

tw_usage_error() {
  printf 'logslice: %s\n' "$*" >&2
  return 2
}

tw_detect_mode() {
  local from=$1
  local to=$2
  local epoch_re='^[0-9]+$'
  local iso_re='^[0-9]{4}-[0-9]{2}-[0-9]{2}[T ][0-9]{2}:[0-9]{2}:[0-9]{2}Z?$'

  if [[ $from =~ $epoch_re && $to =~ $epoch_re ]]; then
    printf 'epoch\n'
    return 0
  fi

  if [[ $from =~ $iso_re && $to =~ $iso_re ]]; then
    printf 'iso\n'
    return 0
  fi

  tw_usage_error 'boundaries must both be epoch seconds or ISO-8601 UTC'
  return 2
}

tw_validate_window() {
  local from=$1
  local to=$2
  local mode=$3
  local from_cmp
  local to_cmp

  if [[ $mode == epoch ]]; then
    if (( from >= to )); then
      tw_usage_error '--from must be earlier than --to'
      return 2
    fi
    return 0
  fi

  from_cmp=${from// /T}
  to_cmp=${to// /T}
  from_cmp=${from_cmp%Z}
  to_cmp=${to_cmp%Z}

  if [[ $from_cmp > $to_cmp || $from_cmp == "$to_cmp" ]]; then
    tw_usage_error '--from must be earlier than --to'
    return 2
  fi

  return 0
}
