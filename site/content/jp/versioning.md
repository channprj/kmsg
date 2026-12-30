# kmsgのバージョン管理

`kmsg`はISO週を含むバージョン形式(HeadVer2)を採用します。

```text
{head}.{yearweek}.{patch}
```

例:

```text
2.2653.0
```

## 正式な値

リポジトリ直下の`VERSION`が唯一の正式な値です。ファイル内には先頭の`v`を付けません。

ビルド時にSwiftPMプラグインが形式を検証し、`BuildVersion`を生成します。`kmsg --version`、`kmsg status`、リリース成果物は同じ値を使います。

## 各フィールド

- `head`: 1以上。破壊的変更または大きな節目で手動で増加し、下げない
- `yearweek`: ISO 8601の週年の下2桁と2桁の週番号。`Asia/Seoul`の月曜00:00に切り替わる
- `patch`: その週の最初は`0`、追加リリースごとに増加

Gitタグには`v`を付けます。

```text
v2.2653.0
```

## 運用ルール

- タグ作成前に`VERSION`を更新
- 新しい週の最初のリリースは`patch=0`
- 同じ週の追加リリースは`patch`だけを増加
- `head`を上げても`patch`は戻さず、週が変わったときだけ`0`へ戻る
- バイナリの報告値とタグが異なる場合、リリースを失敗させる

## バージョン更新

`VERSION`を手作業で編集せず、プロジェクトのコマンドを使います。

```bash
make release
make release-major
```

`make release`は`sh scripts/headver2.sh bump`でバージョンを発行します。`head`は`.headver2`にあり、`make release-major`が上げます。変更前の確認:

```bash
sh scripts/headver2.sh next
```

自動化は、次のバージョン検証、`VERSION`と`.headver2`の更新、`chore(release): v<version>`コミット、注釈付きタグ作成を一つの流れとして実行します。

完全な手順は[英語版バージョン管理](https://github.com/channprj/kmsg/blob/main/VERSIONING.md)を参照してください。
