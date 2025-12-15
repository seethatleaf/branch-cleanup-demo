#!/bin/bash

AGE_LIMIT_MINUTES=10
PROTECTED_BRANCHES="main master develop"

git fetch --all --prune

current_time=$(date +%s)

echo "--------------------------------------------"
echo "Branch cleanup started at: $(date)"
echo "Age limit: $AGE_LIMIT_MINUTES minutes"
echo "--------------------------------------------"

for branch in $(git for-each-ref --format='%(refname:short)' refs/remotes/origin/); do

  branch_name=${branch#origin/}

  # Skip protected branches
  if echo "$PROTECTED_BRANCHES" | grep -w "$branch_name" > /dev/null; then
    echo "Skipping protected branch: $branch_name"
    continue
  fi

  last_commit_time=$(git log -1 --format=%ct origin/$branch_name)
  age_minutes=$(( (current_time - last_commit_time) / 60 ))

  if [ "$age_minutes" -gt "$AGE_LIMIT_MINUTES" ]; then
    echo "Deleting branch: $branch_name (age: $age_minutes minutes)"
    git push origin --delete "$branch_name"
  else
    echo "Keeping branch: $branch_name (age: $age_minutes minutes)"
  fi

done

echo "--------------------------------------------"
echo "Branch cleanup completed"

