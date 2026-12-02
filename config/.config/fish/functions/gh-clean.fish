function gh-clean
ghq list -p | xargs -P 4 -I {} sh -c '
  cd "$1" || exit
  git remote prune origin && gh poi
' _ "{}"
end
