#!/usr/bin/env zsh
#
# Sets up a day of Advent of Code and starts a tutoring session with Claude.
#
#   ./play.sh        # today's puzzle (yesterday's before 07:00, when the new one unlocks)
#   ./play.sh 5      # day 5
#
# Run it again for the same day to refresh puzzle.md (part two shows up once
# part one is solved) and pick the Claude session up where it stopped.

YEAR=2026
ROOT=${0:A:h}
cd $ROOT

# adventofcode.com asks scripts to say who runs them - .contact is not in the repo
AGENT="aoc-play.sh"
[[ -s .contact ]] && AGENT="$AGENT ($(<.contact))"

DAY=$1
if [[ -z $DAY ]]
then
  DAY=$(date +%-d)
  (( $(date +%-H) < 7 )) && DAY=$((DAY - 1))
fi

if [[ $DAY != <1-25> ]]
then
  echo "usage: ./play.sh [day]" >&2
  exit 1
fi

DAY=$((DAY))
DIR=${(l:2::0:)DAY}
URL="https://adventofcode.com/$YEAR/day/$DAY"

[[ -s .session ]] && SESSION=$(<.session)

fetch() {
  curl --silent --fail --user-agent $AGENT ${SESSION:+--cookie} ${SESSION:+session=$SESSION} $1
}

echo "It's day $DAY!"

NEW=false
if ! [[ -d $DIR ]]
then
  NEW=true
  echo "Setting up $DIR ..."
  mkdir $DIR
  cp templates/solution.* $DIR
  printf '\n[[bin]]\nname = "day%s"\npath = "%s/solution.rs"\n' $DIR $DIR >> Cargo.toml
fi

if ! [[ -s $DIR/input.txt ]]
then
  echo "Getting the input ..."
  if [[ -z $SESSION ]]
  then
    echo "  No $YEAR/.session file - put the value of the adventofcode.com 'session' cookie in it and run me again." >&2
  elif ! fetch $URL/input > $DIR/input.txt
  then
    rm -f $DIR/input.txt
    echo "  Could not get the input - is the puzzle unlocked and the cookie in .session still valid?" >&2
  fi
fi

echo "Getting the puzzle ..."
if PAGE=$(fetch $URL) && print -r -- $PAGE | ruby lib/puzzle.rb > $DIR/puzzle.md.new
then
  mv $DIR/puzzle.md.new $DIR/puzzle.md
else
  rm -f $DIR/puzzle.md.new
  echo "  Could not get the puzzle text." >&2
fi

if $NEW
then
  [[ -d node_modules ]] || npm install --silent --save-dev typescript @types/node
  open $URL
  (( $+commands[neovide] )) && neovide $DIR/solution.rb &> /dev/null &!
fi

cd $DIR

TOOLS=(Read Glob Grep "Bash(../run:*)" "Bash(ruby:*)" "Bash(node:*)" "Bash(uv run:*)" "Bash(cargo run:*)")

# Claude keeps its sessions per directory - continue this day's one if it's there
SESSIONS=(~/.claude/projects/${PWD//[^a-zA-Z0-9]/-}/*.jsonl(N))

if (( $#SESSIONS ))
then
  exec claude --continue --allowedTools $TOOLS -- \
    "I've run play.sh again and puzzle.md is refreshed. Read it again - if part two is there now, give me the same kind of briefing for it."
else
  exec claude --allowedTools $TOOLS -- \
    "Day $DAY is set up. Read puzzle.md and take a look at input.txt, then give me your opening briefing."
fi
