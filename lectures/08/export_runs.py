"""MLflow の記録（条件・結果・トレース）を、比べやすいように書き出す。

トレースの検索結果は、教材の本文を除き、回とページ番号だけを出す。
"""

import json
from pathlib import Path

import mlflow

ROOT = Path(__file__).resolve().parents[2]
mlflow.set_tracking_uri(f"sqlite:///{ROOT / '.cache' / 'mlflow' / 'mlflow.db'}")
experiment = mlflow.get_experiment_by_name("lec08-gate")
runs = mlflow.search_runs([experiment.experiment_id], order_by=["start_time ASC"], output_format="list")

for run in runs:
    print(f"\n===== run: {run.info.run_name}（{run.data.tags.get('gate')}） =====")
    print("[条件]", json.dumps(run.data.params, ensure_ascii=False, sort_keys=True))
    print("[結果]", json.dumps({k: round(v, 4) for k, v in run.data.metrics.items()}, sort_keys=True))
    try:
        rounds = mlflow.artifacts.load_dict(f"runs:/{run.info.run_id}/gate_result.json")["rounds"]
    except Exception as e:  # 途中で止まった run には、結果のファイルがない
        print("[ケース] 結果のファイルがありません:", type(e).__name__)
        continue
    for i, one_round in enumerate(rounds, 1):
        for r in one_round:
            print(f"[ケース] {i} 回目 {r['id']}: 合格={r['passed']} 検索したページ={r['retrieved']} "
                  f"トークン={r['input_tokens']}/{r['output_tokens']} {r['latency_sec']} 秒")
            print("    回答:", r["answer"].replace("\n", " ")[:300])

by_name = {run.info.run_name: run for run in runs}
if {"変更前", "出典の指示なし"} <= by_name.keys():
    a, b = (by_name[n].data.params for n in ("変更前", "出典の指示なし"))
    print("\n[比較] 変更前 → 出典の指示なし で違う条件:",
          {k: (a.get(k), b.get(k)) for k in sorted(a.keys() | b.keys()) if a.get(k) != b.get(k)})
    traces = mlflow.search_traces(locations=[experiment.experiment_id],
                                  run_id=by_name["出典の指示なし"].info.run_id, return_type="list")
    print("[トレース] 出典の指示なし:", len(traces), "件")
    for trace in traces:
        print("  ---")
        for span in trace.data.spans:
            seconds = (span.end_time_ns - span.start_time_ns) / 1e9
            line = f"  {span.name} ({seconds:.2f} 秒)"
            if span.name == "search_materials":
                out = span.outputs
                for _ in range(2):  # 出力は JSON の文字列で入っている
                    if isinstance(out, str):
                        try:
                            out = json.loads(out)
                        except ValueError:
                            break
                hits = out.get("results", []) if isinstance(out, dict) else []
                line += f" 検索したページ={[(h.get('lecture'), h.get('page')) for h in hits]}"
            print(line)
