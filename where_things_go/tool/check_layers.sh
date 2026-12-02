#!/usr/bin/env bash
# Dependencies point down: screens -> models -> repositories -> the world.
# Prints every file in lib/ that breaks the rule. Prints nothing when it holds.
#   1. package:http only in core/api and *_repository.dart
#   2. package:flutter/material never in a model, a repository or core/api
cd "$(dirname "$0")/.." || exit 1

out=$(
  grep -rl "package:http" lib/ | grep -v -e core/api -e _repository.dart
  grep -rl "package:flutter/material" lib/ | grep -e _model.dart -e _repository.dart -e core/api
)

if [ -n "$out" ]; then
  echo "$out"
  exit 1
fi
