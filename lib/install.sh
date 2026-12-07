#!/bin/bash
# Astraon Ai Game Studio: SOUL.md와 스킬을 ~/.hermes/profiles/에 적용한다.
# 기존 파일은 ~/.hermes/astraon-backups/<시각>/ 에 백업한다. config.yaml, .env는 건드리지 않는다.
# producer 파일은 추가 Producer 프로필(producer-ii, producer-iii, ...)에도 같이 적용하고,
# 각 SOUL.md 끝에 그 프로필 이름을 적는다.
set -euo pipefail

LIB="$(cd "$(dirname "$0")" && pwd)"; SRC="$(dirname "$LIB")/profiles"
DEST="$HOME/.hermes/profiles"
BACKUP="$HOME/.hermes/astraon-backups/$(date +%Y%m%d-%H%M%S)"

# 소스 폴더 $1을 프로필 $2에 적용한다
apply() {
  local dir="$1" name="$2"
  local target="$DEST/$name"
  mkdir -p "$BACKUP/$name"
  [ -f "$target/SOUL.md" ] && cp "$target/SOUL.md" "$BACKUP/$name/SOUL.md"
  cp "$dir/SOUL.md" "$target/SOUL.md"

  # Producer는 SOUL.md 끝에 자기 프로필 이름을 적는다 (여러 Producer 구분용)
  if [ "$(basename "$dir")" = "producer" ]; then
    if [ "$name" = "producer" ]; then first="yes (the studio owner's Producer)"; else first="no"; fi
    {
      echo
      echo "## This profile"
      echo
      echo "Written by install.sh. Do not edit."
      echo
      echo "- Profile name: \`$name\`"
      echo "- First Producer: $first"
    } >> "$target/SOUL.md"
  fi

  if [ -d "$dir/skills" ]; then
    mkdir -p "$target/skills"
    for skill in "$dir"/skills/*/; do
      sname="$(basename "$skill")"
      if [ -d "$target/skills/$sname" ]; then
        mkdir -p "$BACKUP/$name/skills"
        mv "$target/skills/$sname" "$BACKUP/$name/skills/$sname"
      fi
      cp -R "$skill" "$target/skills/$sname"
    done
  fi
  # 더 이상 쓰지 않는 스킬은 백업 폴더로 옮긴다 (retired-skills.txt에 한 줄에 하나)
  if [ -f "$dir/retired-skills.txt" ]; then
    while IFS= read -r old || [ -n "$old" ]; do
      [ -z "$old" ] && continue
      if [ -d "$target/skills/$old" ]; then
        mkdir -p "$BACKUP/$name/skills"
        mv "$target/skills/$old" "$BACKUP/$name/skills/$old"
        echo "  정리: $name 스킬 $old 제거(백업됨)"
      fi
    done < "$dir/retired-skills.txt"
  fi
  echo "적용: $name"
}

for dir in "$SRC"/*/; do
  name="$(basename "$dir")"
  if [ ! -d "$DEST/$name" ]; then
    echo "건너뜀: $name 프로필이 없습니다 (먼저 hermes profile create $name)"
  else
    apply "$dir" "$name"
  fi
  # 추가 Producer: producer-ii, producer-iii, producer-iv ... (로마 숫자, 소문자)
  if [ "$name" = "producer" ]; then
    for extra in "$DEST"/producer-*/; do
      [ -d "$extra" ] || continue
      ename="$(basename "$extra")"
      if [[ "$ename" =~ ^producer-[ivxl]+$ ]]; then
        apply "$dir" "$ename"
      else
        echo "건너뜀: $ename (추가 Producer 이름은 producer-ii, producer-iii 같은 형식)"
      fi
    done
  fi
done

# Producer가 직접 실행하는 스튜디오 스크립트 (repo-sync 스킬): ~/Workspace/_studio/tools/
TOOLS="$HOME/Workspace/_studio/tools"
mkdir -p "$TOOLS"
for t in project-git.sh project-clean.sh; do
  [ -f "$LIB/$t" ] && cp "$LIB/$t" "$TOOLS/$t" && chmod +x "$TOOLS/$t" && echo "도구: $TOOLS/$t"
done

echo "백업: $BACKUP"
[ "${ASTRAON_QUIET:-0}" = 1 ] || echo "완료. hermes gateway restart 후 새 대화부터 적용됩니다."
