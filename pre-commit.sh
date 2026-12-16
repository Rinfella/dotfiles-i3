#!/usr/bin/env bash

# Simple pre-commit hook for basic linting & formatting

staged_files=$(git diff --cached --name-only --diff-filter=ACM | grep -E '\.(sh|bash|py|lua)$' || true)

if [[ -z "$staged_files" ]]; then
	echo "No relevant files staged."
	exit 0
fi

echo "Running linters on staged files..."

# Shell scripts: shellcheck + shfmt
for file in $staged_files; do
	if [[ "$file" =~ \.sh$ || "$file" =~ \.bash$ ]]; then
		shellcheck "$file" || exit 1
		shfmt -w "$file" || exit 1
	fi
	if [[ "$file" =~ \.py$ ]]; then
		ruff --fix "$file" || exit 1
	fi
	if [[ "$file" =~ \.lua$ ]]; then
		stylua "$file" || exit 1
	fi
	git add "$file"
done

echo "Linters complete."
