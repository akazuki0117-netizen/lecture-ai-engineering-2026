#!/usr/bin/env bash
# 第7回 演習 STEP 3〜5 と宿題（基礎）で answer.md に書く記録を集め、lectures/07/runs/ に残す。
# アカウント ID（12 桁）とメールアドレスは <ACCOUNT_ID>・<EMAIL> に置き換える。画面の URL は残さない。
# 使い方: STEP 4 の apply と、STEP 5 で画面から 1 回質問したあと、リポジトリ直下で
#   bash lectures/07/collect.sh
set -u
cd "$(dirname "$0")/../.." || exit 1
RUNS="$PWD/lectures/07/runs"
mkdir -p "$RUNS"
cd simplechat/terraform || exit 1
mask() { sed -E 's/[0-9]{12}/<ACCOUNT_ID>/g; s/[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}/<EMAIL>/g; s#https://[a-z0-9]+\.cloudfront\.net#<CLOUDFRONT_URL>#g; s#https://[a-z0-9]+\.execute-api\.[a-z0-9-]+\.amazonaws\.com#<API_URL>#g'; }

echo "== plan（day7.tfplan）の aws_lambda_function.chat のブロック"
if [ -f day7.tfplan ]; then
  terraform show -no-color day7.tfplan | mask > "$RUNS/plan_full.txt"
  awk '/# aws_lambda_function.chat will be created/{p=1} p{print} p&&/^    }$/{exit}' "$RUNS/plan_full.txt" | tee "$RUNS/plan_lambda.txt"
  grep -E '^Plan:' "$RUNS/plan_full.txt" | tee "$RUNS/plan_lastline.txt"
else
  echo "day7.tfplan がありません（STEP 3 の plan を作った Codespace で実行してください）" | tee "$RUNS/plan_lambda.txt"
fi

echo "== output（URL とアカウント ID は除く）"
{ echo "cloudfront_distribution_id = $(terraform output -raw cloudfront_distribution_id)"
  echo "model_id = $(terraform output -raw model_id)"
  echo "aws_region = $(terraform output -raw aws_region)"; } | mask | tee "$RUNS/output.txt"

echo "== ログインせずに API を呼んだ結果"
curl -s -i -X POST "$(terraform output -raw chat_api_endpoint)" \
  -H 'Content-Type: application/json' \
  -d '{"message":"hello","conversationHistory":[]}' | mask | tee "$RUNS/curl_unauth.txt"
echo

echo "== Lambda のログ（直近 30 分）"
aws logs tail "/aws/lambda/$(terraform output -raw chat_lambda_function_name)" --since 30m \
  --filter-pattern '?"Using model" ?"Bedrock response" ?REPORT ?Switching ?Error' | mask | tee "$RUNS/lambda_logs.txt"

echo "== terraform state list"
terraform state list | mask | tee "$RUNS/state_list.txt"

echo
echo "完了: $RUNS に保存しました。push する前に、アカウント ID・メールアドレス・URL が伏せられているかを目で確かめてください:"
echo "  grep -rnE '[0-9]{12}|@|cloudfront\.net|execute-api' lectures/07/runs || echo 伏せ漏れなし"
