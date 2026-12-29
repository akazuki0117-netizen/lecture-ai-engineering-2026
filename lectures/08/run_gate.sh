#!/usr/bin/env bash
# 第8回 演習（STEP 1〜3）と宿題（基礎：予備のモデル）をまとめて実行し、lectures/08/runs/ に残す。
# Codespaces で 1 回実行する（約 5〜10 分）。
# 使い方: bash lectures/08/run_gate.sh
set -u
RUNS=lectures/08/runs
TARGET='- 根拠ごとに「第N回・PDF p.N」を付ける。資料に記載された例・誤答・過去の仕様を区別する。'

if ! git diff --quiet HEAD -- app/agent.py; then
  echo "app/agent.py に未 commit の変更があります。元に戻すか commit してから実行してください。"
  exit 1
fi
trap 'git restore app/agent.py' EXIT
mkdir -p "$RUNS"

# gate <記録の名前> [ゲートの引数...]: ゲートを実行し、表示と終了コードを <記録の名前>.txt に残す
gate() {
  local file="$RUNS/$1.txt"; shift
  echo "===== $file ====="
  uv run --with mlflow==3.18.0 python -m app.gate "$@" 2>&1 | tee "$file"
  echo "終了コード: ${PIPESTATUS[0]}" | tee -a "$file"
  sleep 20
}

# ---- 演習 ----
gate step1 --name 変更前

# STEP 2：出典の指示の 1 行だけを消す
grep -vxF -- "$TARGET" app/agent.py > /tmp/agent.py && cp /tmp/agent.py app/agent.py
git diff -- app/agent.py | tee "$RUNS/step2.diff"
if [ "$(git diff --numstat -- app/agent.py | cut -f1,2)" != "$(printf '0\t1')" ]; then
  echo "消えたのが 1 行だけではないので、止めます。"
  exit 1
fi
uv run pytest -q 2>&1 | tail -1 | tee "$RUNS/step2_pytest.txt"
gate step2 --name 出典の指示なし

git restore app/agent.py
gate step3 --name 元に戻した

# ---- 宿題（基礎） ----
# 講師のベースラインとは測った日が違うので、元のモデルも同じ時間帯に 3 回測っておく
gate homework_main --repeat 3 --name 元のモデル
AIE_MODEL=gemini-3.1-flash-lite gate homework_backup --repeat 3 --name 予備モデル

# ---- MLflow の記録を書き出す ----
uv run --with mlflow==3.18.0 python lectures/08/export_runs.py 2>&1 | tee "$RUNS/mlflow_export.txt"
echo "完了: $RUNS に記録しました"
