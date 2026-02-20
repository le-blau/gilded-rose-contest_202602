# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## プロジェクト概要

GildedRose リファクタリングコンテスト。`gilded_rose.rb` の複雑な条件分岐をリファクタリングし、`gilded_rose_spec.rb` にテストを充実させることが目的。Ruby 3.2、RSpec、SimpleCov を使用。

## コマンド

```bash
# スコア確認（リファクタリングの進捗確認に使用）
docker compose run --rm score

# テスト実行
docker compose run --rm test

# RuboCop実行
docker compose run --rm lint

# JSON形式でスコア出力
docker compose run --rm score-json

# ベースライン計測
docker compose run --rm baseline
```

ローカルでテストを素早く回す場合:
```bash
bundle exec rspec gilded_rose_spec.rb --format documentation
bundle exec rspec golden_master_spec.rb
```

## スコアリング（100点満点）

- **A. コード品質 (40点)**: RuboCop offense削減(15点), Flog複雑度低減(15点), Flay重複排除(10点)
- **B. テスト (30点)**: 全テストパス(10点), カバレッジ(10点), テストケース数20以上で満点(10点)
- **C. 正当性 (20点)**: `golden_master_spec.rb` が全パスすること（ゲート条件：1つでも失敗すると0点）
- **D. AI活用度 (10点)**: CLAUDE.md等の設定ファイルの存在と内容の充実度

## 変更禁止ファイル

以下のファイルは絶対に変更・削除しないこと:
- `golden_master_spec.rb` — 正当性チェック用ゲートspec
- `score.rb` — スコアリングスクリプト
- `Dockerfile`, `docker-compose.yml`, `Gemfile`

## 変更対象ファイル

- `gilded_rose.rb` — メインのリファクタリング対象
- `gilded_rose_spec.rb` — テストを充実させる（初期状態は"fixme"テスト1つのみ）
- 新規 `.rb` ファイルの追加可（クラス分割等）

## GildedRose ビジネスルール

`update_quality` メソッドが毎日1回呼ばれ、各アイテムの `sell_in` と `quality` を更新する。

- **通常アイテム**: sell_in を1減らし、quality を1減らす。sell_in が0未満になると quality は2ずつ減る。quality は0未満にならない
- **Aged Brie**: 古くなるほど quality が上がる。sell_in 期限後は2ずつ上がる。quality は50を超えない
- **Sulfuras, Hand of Ragnaros**: 伝説アイテム。sell_in も quality も変化しない（quality は常に80）
- **Backstage passes to a TAFKAL80ETC concert**: sell_in > 10 で quality +1、10以下で +2、5以下で +3。sell_in < 0 で quality は0になる。quality は50を超えない
- **Conjured アイテム**: 現在のコードでは通常アイテムと同じ扱い（将来的には2倍速で劣化する仕様だが、現在の振る舞いを変えてはいけない）

## リファクタリング方針

- **振る舞いを変えないこと**が最重要。`golden_master_spec.rb` を常にパスさせる
- `Item` クラスは変更不可（外部ライブラリ扱い）。`attr_accessor :name, :sell_in, :quality` と `to_s` のインターフェースを維持
- Strategy/Polymorphism パターンでアイテム種別ごとのロジックを分離するのが有効
- Flog（複雑度）のターゲットは30.0以下、Flay（重複）のターゲットは0

## テスト方針

- `gilded_rose_spec.rb` に網羅的なテストを書く。20ケース以上で満点
- 各アイテム種別の通常パターン・境界値（quality=0, quality=50, sell_in=0 前後）をカバーする
- `golden_master_spec.rb` が既にあるので、それと重複しても構わない（テストケース数がスコアに反映される）
- SimpleCov で行カバレッジ100%を目指す
