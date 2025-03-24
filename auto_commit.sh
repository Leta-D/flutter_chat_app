
#!/bin/bash

# Commit each changed Dart file separately
git status --short

git diff --name-only --diff-filter=ACM |
while IFS= read -r file; do
    git add -- "$file"
    export GIT_AUTHOR_DATE="2025-03-24 10:00:00"
    export GIT_COMMITTER_DATE="2025-03-24 10:00:00"
    git commit -m "Update $file"
done

echo "Finished processing changed files."
