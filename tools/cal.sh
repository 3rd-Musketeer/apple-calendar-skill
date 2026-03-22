#!/bin/bash
# Print a calendar grid optimized for LLM agents.
# Usage:
#   cal.sh          # current week + next week
#   cal.sh 4        # current week + next 3 weeks

weeks=${1:-2}
today=$(date +%Y-%m-%d)
dow=$(date +%u)  # 1=Mon, 7=Sun
monday_offset=$(( dow - 1 ))

declare -a WD=(一 二 三 四 五 六 日)

echo "今天: $today 周${WD[$((dow-1))]}"
echo ""
echo "  日期       周  差"
echo "-------------------"

total_days=$(( weeks * 7 ))
start=$(( -monday_offset ))

for (( i=start; i<start+total_days; i++ )); do
    if (( i >= 0 )); then v="+${i}"; else v="$i"; fi
    d=$(date -j -v${v}d +%Y-%m-%d)
    wd_num=$(date -j -v${v}d +%u)
    wd="周${WD[$((wd_num-1))]}"
    delta=$i
    if (( delta > 0 )); then sign="+"; else sign=""; fi
    marker=""
    [[ "$d" == "$today" ]] && marker=" ◀ TODAY"
    echo "  ${d}  ${wd}  ${sign}${delta}${marker}"
    if [[ $wd_num -eq 7 && $i -lt $((start+total_days-1)) ]]; then echo ""; fi
done
exit 0
