# 第7回 解答

## 演習

<!-- アカウント ID・メールアドレス・トークン・パスワード・画面の URL は書かないでください。`aws sts get-caller-identity` の `Arn` にはメールアドレスが含まれるので貼りません。plan は、problem.md の STEP 3 の手順 5 のコマンド（`terraform show -no-color day7.tfplan | sed ...`）の結果から貼ります。終わらなかった STEP は、空欄のままでかまいません。 -->

- STEP 3 の plan の最後の行：`Plan: 36 to add, 0 to change, 0 to destroy.`
- STEP 3 の plan のうち、`aws_lambda_function.chat` のブロック（`# aws_lambda_function.chat will be created` の行から、対応する `}` まで）：

```text
  # aws_lambda_function.chat will be created
  + resource "aws_lambda_function" "chat" {
      + architectures                  = (known after apply)
      + arn                            = (known after apply)
      + code_sha256                    = (known after apply)
      + filename                       = "./.build/chat_lambda.zip"
      + function_name                  = "simplechat-chat"
      + handler                        = "index.lambda_handler"
      + id                             = (known after apply)
      + invoke_arn                     = (known after apply)
      + last_modified                  = (known after apply)
      + memory_size                    = 128
      + package_type                   = "Zip"
      + publish                        = false
      + qualified_arn                  = (known after apply)
      + qualified_invoke_arn           = (known after apply)
      + region                         = "us-east-1"
      + reserved_concurrent_executions = -1
      + response_streaming_invoke_arn  = (known after apply)
      + role                           = (known after apply)
      + runtime                        = "python3.14"
      + signing_job_arn                = (known after apply)
      + signing_profile_version_arn    = (known after apply)
      + skip_destroy                   = false
      + source_code_hash               = "97za2F2JQ5p2DkQFhVZZKgsRebHPG5rElraaqnXIPoM="
      + source_code_size               = (known after apply)
      + tags_all                       = {
          + "Environment" = "Dev"
          + "ManagedBy"   = "Terraform"
          + "Project"     = "simplechat"
        }
      + timeout                        = 30
      + version                        = (known after apply)

      + environment {
          + variables = {
              + "MODEL_ID"                = "us.amazon.nova-lite-v1:0"
              + "SHARED_BEDROCK_ROLE_ARN" = "arn:aws:iam::<ACCOUNT_ID>:role/simplechat-shared-bedrock"
            }
        }

      + ephemeral_storage (known after apply)

      + logging_config (known after apply)

      + tracing_config (known after apply)
    }
```

- STEP 4 の apply の最後の行：`Apply complete! Resources: 36 added, 0 changed, 0 destroyed.`（`terraform state list` でも、data を除いて 36 件のリソースがあることを確かめた）
- STEP 4 の `cloudfront_distribution_id`：`E13SQ5KXQ649IP`
- STEP 5 のログイン前の API の結果（`curl` の 1 行目）：`HTTP/2 401`（本文は `{"message":"Unauthorized"}`。[runs/curl_unauth.txt](runs/curl_unauth.txt)）
- STEP 5 の Lambda のログ（STEP 5 の手順 7 のコマンドで表示された行）：

```text
2026-12-05T14:33:29.479000+00:00 2026/12/05/[$LATEST]5c8b62b302fa47adb194d97a66b15ce7 Using model: us.amazon.nova-lite-v1:0
2026-12-05T14:33:30.333000+00:00 2026/12/05/[$LATEST]5c8b62b302fa47adb194d97a66b15ce7 Bedrock response: {"output": {"message": {"content": [{"text": "こんばんは！今日はどんなことをしたいですか？本を読んだり、映画を見たり、趣味を楽しんだりするのもいいですね。何かお手伝いできることがあれば、いつでも私に聞いてくださいね！"}], "role": "assistant"}}, "stopReason": "end_turn", "usage": {"inputTokens": 6, "outputTokens": 52, "totalTokens": 58, "cacheReadInputTokenCount": 0, "cacheWriteInputTokenCount": 0}}
2026-12-05T14:33:30.340000+00:00 2026/12/05/[$LATEST]5c8b62b302fa47adb194d97a66b15ce7 REPORT RequestId: a26e436d-20b2-4e61-af3a-da7687c769c0	Duration: 2590.71 ms	Billed Duration: 2928 ms	Memory Size: 128 MB	Max Memory Used: 90 MB	Init Duration: 336.62 ms
2026-12-05T14:34:08.893000+00:00 2026/12/05/[$LATEST]5c8b62b302fa47adb194d97a66b15ce7 Using model: us.amazon.nova-lite-v1:0
2026-12-05T14:34:09.622000+00:00 2026/12/05/[$LATEST]5c8b62b302fa47adb194d97a66b15ce7 Bedrock response: {"output": {"message": {"content": [{"text": "LoRA（Low-Rank Adaptation）は、大規模言語モデルを効率的に微調整するための方法で、特定のタスクやデータセットに特化した小さなパラメータのみを学習し、モデルの全体的なサイズや計算コストを大幅に削減します。"}], "role": "assistant"}}, "stopReason": "end_turn", "usage": {"inputTokens": 74, "outputTokens": 67, "totalTokens": 141, "cacheReadInputTokenCount": 0, "cacheWriteInputTokenCount": 0}}
2026-12-05T14:34:09.624000+00:00 2026/12/05/[$LATEST]5c8b62b302fa47adb194d97a66b15ce7 REPORT RequestId: b7d98134-ca45-4af3-a7fd-567018582ba0	Duration: 731.12 ms	Billed Duration: 732 ms	Memory Size: 128 MB	Max Memory Used: 90 MB
```

- 気づき・疑問：
  - 同じ Lambda で、1 回目は 2,590 ms（そのうち起動の準備 `Init Duration` が 337 ms）、2 回目は 731 ms だった。1 回目だけ遅いのは、起動の準備（コールドスタート）に加えて、Bedrock への最初の接続にも時間がかかったからだと思う。ただ、2 回だけなので、どちらの影響が大きいかは分からない。
  - 2 回目の質問は 1 行だけなのに、入力が 74 トークンだった（1 回目は 6）。前の質問と回答も入力に含まれるので、会話が続くほど入力が増える。
  - ログイン前に API を呼ぶと、Lambda まで届かずに API Gateway が 401 を返した。応答に `access-control-allow-origin: *` があり、CORS はどこからでも許しているが、認証は別にかかっている。CORS と認証は別の仕組みだと分かった。
  - plan を読むと、Lambda は 128 MB・タイムアウト 30 秒・`publish = false`（版を残さない）で作られる。ログでは最大 90 MB 使っていたので、メモリには余裕がある。

## 宿題

<!-- 基礎・実装・発展1・発展2の順に進め、できたところまで書いて提出します。 -->

- どこまで進んだか：基礎
- やったこと：演習の STEP 5 まで終えた状態で、ログ・`terraform state list`・`curl` の結果・Terraform のファイルから、動作・公開範囲・構成を記録した。月額試算は、ログの `usage` と、AWS が公開している料金データ（Price List。us-east-1）の単価から計算した。記録は [collect.sh](collect.sh) でまとめて取り、アカウント ID・メールアドレス・URL を伏せて [runs/](runs/) に残した。
- 基礎の記録（動作・公開範囲・構成・月額試算。実装・発展1・発展2 は下の欄に書きます）：

  **動作**（[runs/lambda_logs.txt](runs/lambda_logs.txt)。時刻は日本時間）

  | 時刻 | 質問 | モデル | 入力／出力トークン | 実行時間（課金） | 最大メモリ |
  |---|---|---|---|---|---|
  | 12/5 23:33:29 | 1 回目（あいさつ） | `us.amazon.nova-lite-v1:0` | 6 / 52 | 2,590.71 ms（2,928 ms。うち起動の準備 336.62 ms） | 90 / 128 MB |
  | 12/5 23:34:08 | 2 回目（LoRA について） | `us.amazon.nova-lite-v1:0` | 74 / 67 | 731.12 ms（732 ms） | 90 / 128 MB |

  - ブラウザでログインしてから 2 回質問し、2 回とも回答が表示された。ログの `Using model:` で、Nova Lite（米国のリージョンをまたぐ推論プロファイル）を使ったことを確かめた。
  - どちらも `stopReason` は `end_turn` で、途中で切れていない。

  **公開範囲**

  | 対象 | 誰が使えるか | ログインしないとできないこと |
  |---|---|---|
  | 画面の URL（CloudFront） | URL を知っている人なら誰でも、ログイン画面までは開ける。S3 バケットは公開を止めていて（`block_public_acls` などが true）、CloudFront を通してしか読めない | チャットの画面を使うこと |
  | API（API Gateway の `POST /chat`） | Cognito のトークンを持つ人だけ（`authorization = "COGNITO_USER_POOLS"`）。トークンなしで呼ぶと 401 | 質問を送ること、つまり Bedrock を呼ぶこと |
  | サインアップ | 誰もできない（`allow_admin_create_user_only = true`）。ユーザーは `terraform.tfvars` の `allowed_emails` に書いた 1 人だけを、Terraform が作った | — |

  - 画面のファイル（HTML・JS）は誰でも取得できる。API の URL や Cognito の ID も `config.js` に入っているので見えるが、トークンがないと API は使えない。
  - `OPTIONS`（CORS の事前確認）だけは認証なし（`authorization = "NONE"`）。応答を返すだけで、Lambda は呼ばない。

  **構成**（[runs/state_list.txt](runs/state_list.txt)。data を除いて 36 件）

  | 役割 | AWS のサービス | 対応するリソース |
  |---|---|---|
  | 画面の配信（CDN） | CloudFront | `aws_cloudfront_distribution.website`、`aws_cloudfront_origin_access_control.website` |
  | 画面ファイルの保存 | S3 | `aws_s3_bucket.website`、`aws_s3_bucket_public_access_block.website`、`aws_s3_bucket_policy.website`、`aws_s3_bucket_cors_configuration.website`、`aws_s3_object.index_html`、`aws_s3_object.config_js`、`aws_s3_object.frontend[...]`（2 件） |
  | 利用者の認証 | Cognito | `aws_cognito_user_pool.chatbot`、`aws_cognito_user_pool_client.chatbot`、`aws_cognito_user.allowed[0]` |
  | API の入口 | API Gateway | `aws_api_gateway_rest_api.chatbot`、`aws_api_gateway_resource.chat`、`aws_api_gateway_method.chat_post`、`aws_api_gateway_integration.chat_post`、`aws_api_gateway_authorizer.cognito`、`aws_api_gateway_deployment.chatbot`、`aws_api_gateway_stage.prod`、CORS 用の `options[...]`（method・integration・応答で 8 件）と `gateway_response.cors[...]`（2 件） |
  | アプリの処理 | Lambda | `aws_lambda_function.chat`、`aws_lambda_permission.api_gateway`、`aws_iam_role.chat_lambda`、`aws_iam_role_policy_attachment.chat_lambda_basic` |
  | 回答の生成 | Bedrock（Nova Lite） | Bedrock そのものは作らない。呼ぶ権限が `aws_iam_role_policy.chat_lambda_bedrock`、モデル ID が Lambda の環境変数 `MODEL_ID` |
  | ログ | CloudWatch Logs | `aws_cloudwatch_log_group.chat_lambda`（保持 7 日） |

  **月額試算**

  - 前提：
    - 質問数：利用者 100 人 × 1 日 10 回 × 20 日 = **20,000 回／月**
    - 1 回あたりのトークン数：ログの 2 回目（入力 74・出力 67）を基本にした。前の会話を含んだ、続けて質問したときの値だから。比較のため、1 回目の値（6・52）と、長い会話を想定した値（入力 1,000・出力 300。自分で置いた仮定）も計算した。
    - 単価（Nova Lite、us-east-1、オンデマンド。AWS Price List で確認）：入力 $0.00006／1,000 トークン、出力 $0.00024／1,000 トークン（100 万トークンあたり $0.06 と $0.24）
  - 推論の月額 = 質問数 ×（入力トークン数 × 入力単価 ＋ 出力トークン数 × 出力単価）

    | 1 回あたりのトークン | 1 回あたり（USD） | 月額（USD） |
    |---|---|---|
    | 入力 74・出力 67（基本） | 0.00002052 | **約 0.41** |
    | 入力 6・出力 52（1 回目） | 0.00001284 | 約 0.26 |
    | 入力 1,000・出力 300（長い会話の仮定） | 0.000132 | 約 2.64 |

  - 推論以外（無料利用枠を引く前。単価は同じく Price List で確認）：
    - Lambda：リクエスト 20,000 × $0.20／100 万 = $0.004。実行時間は、ログの課金時間 2 回の平均 1.83 秒を使い、20,000 × 0.125 GB × 1.83 秒 = 4,575 GB 秒 × $0.0000166667 = 約 $0.08
    - API Gateway（REST）：ブラウザは `POST` の前に `OPTIONS` も送るので 2 倍の 40,000 回と見て、× $3.50／100 万 = 約 $0.14
    - CloudFront・S3・CloudWatch Logs・Cognito：計算していない。画面のファイルは小さく、ログも 7 日で消えるので少額だと思うが、確かめていない。
  - 合計（基本）：推論 約 $0.41 ＋ Lambda 約 $0.08 ＋ API Gateway 約 $0.14 = **約 $0.63／月**（計算していないサービスを除く）
  - 無料利用枠の条件（Lambda・API Gateway・Cognito など）は、まだ確かめていない。
- AI ツールを使った箇所と、自分で確かめた範囲：
  - AI ツール（Claude Code）を使った箇所：手順の確認、記録をまとめて取って伏せ字にするスクリプト（[collect.sh](collect.sh)）の作成、料金データからの単価の取り出し、月額の計算、この answer.md の下書き。
  - 自分で確かめた範囲：Codespaces での SSO ログイン・`terraform init／plan／apply`・`collect.sh` の実行、ブラウザでのログインと 2 回の質問、ログ・plan・`curl` の結果を読んで表の値と合っていること。
- 気づき・疑問：
  - 20,000 回質問しても、推論は月 $0.41 だった。この規模では、推論より API Gateway や Lambda のほうが高くなる。モデルの料金だけ見ていると、全体の費用を見誤ると思った。
  - 出力の単価は入力の 4 倍で、今回の 2 回とも費用の 8 割以上が出力だった。ただ、会話が長くなると入力が積み上がるので、長い会話では入力の割合が増える。履歴を何回分まで送るかで、費用が変わると思う。
  - 画面の URL は誰でも開けるが、使えるのは Terraform で作った 1 人だけだった。公開範囲は「URL を知っているか」ではなく、「API がトークンを求めるか」と「誰がアカウントを作れるか」で決まっている。

### 実装 の記録

<!-- 実装まで進んだら書きます。 -->

- 変更したところと理由：
- plan の差分（最後の行と、変わるリソース）：
- 変更の前後の結果（同じ質問での違い）：
- 戻し方と、戻した結果：

### 発展1 の記録

<!-- 発展1 まで進んだら書きます。API キーは書きません。 -->

- 接続先と、使ったモデル：
- API の仕様（認証・リクエストとレスポンスの形）：
- API キーの渡し方：
- 観測した失敗と、その原因・修正の根拠：
- 動作の結果（Lambda のログなど）：
- 元に戻した結果（発展2 に進む場合。plan の最後の行と、ログの `Using model:`）：

### 発展2 の記録

<!-- 発展2 まで進んだら書きます。plan やログは、必要な部分を貼り付けてかまいません（アカウント ID・メールアドレスは伏せます。plan は STEP 3 の手順 5 のコマンドの結果から貼ります）。 -->

- 2-1 判断の基準（Green を出す前に決めたもの）：
- 2-1 Green の変更：
- 2-1 各段階の plan の最後の行（エイリアス化・カナリア・切り替え・切り戻し）：
- 2-1 カナリアの結果（バージョンごとの回数、ログで見た違い）：
- 2-1 切り替えたか、切り戻したか、その理由：
- 2-1 切り戻しにかかった時間：
- 2-1 Terraform を通さずに切り戻したときの plan と、どちらにそろえたか：
- 2-2 使った AI と、指示（貼り付け）：
- 2-2 ① デプロイの報告と、自分の判断：
- 2-2 ② カナリアの状況の報告と、自分の判断：
- 2-2 ③ 切り替えの報告と、自分の判断：
- 2-2 AI の誤り・ルールに反した動き、自分で行った 2-1 との違い：

## 片付け

<!-- 宿題まで書き終え、もう AWS を使わないと決めたときに片付けて、この欄を書いて push します。
     期限を過ぎても発展を続ける場合は「後で行う」を選んで予定の時期を書き、片付けたらこの欄を書き直して push します。 -->

- 片付けの状況：済
- `terraform destroy` の最後の行：`Destroy complete! Resources: 36 destroyed.`（CloudFront の削除に 3 分 6 秒かかった）
- state 用のバケットの削除（`delete-state-bucket.sh` の最後の行。バケット名に含まれるアカウント ID は伏せます）：`バケット simplechat-tfstate-<ACCOUNT_ID>-us-east-1 を削除しました。`（版 11 件・削除マーカー 6 件を消してから削除された）
