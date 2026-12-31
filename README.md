# CFP Review App

PicoRubyKaigi 2026 Assemble のプロポーザルレビューに使う [Funicular](https://github.com/picoruby/funicular)（PicoRuby.wasm） 製の静的アプリです。  
データソースは Google フォームで、応募受付ほかメールの送信、タイムテーブル機能はありません。


## レビュアーの使い方

配られたリンクを開いて「Google でサインイン」をクリックすると、初回のみ「このアプリは Google で確認されていません」と表示されます。「詳細」→「(アプリ名) に移動」で進んでください。

一覧からプロポーザルを開き、1〜5の点数を付けて保存します。  
自分が採点して保存すると、ほかの人の採点とコメントが見えるようになります。

自分のプロポーザルも一覧に出ますが、採点はできません。ほかの人の点数は見えますが、コメントは見えません。

プロポーザルにはタグを付けられます。

採否は一覧か詳細の Accept / Waitlist / Reject で決めます。押した時点では選考中の状態で、
詳細の Finalize State を押すと確定します。

## ローカルで動かす

```
ruby -run -e httpd . -p 8917
```

- <http://localhost:8917/dev.html>
  - テストデータ。OAuth 不要
- `http://localhost:8917/#<シートID>`
  - 本番データ。要サインイン

シートIDは URL のフラグメントで渡します。localStorage に保存するので2回目以降はドメインのみで開きます。

## セットアップ

### OAuth クライアントID

[Google Cloud コンソール](https://console.cloud.google.com)で作成し、`config.js` の`CFP_CLIENT_ID` に貼ります。非秘匿値なのでコミットして構いません。

1. プロジェクトを作る
2. Google Sheets API を有効にする
3. OAuth 同意画面: ユーザーの種類は External、公開状態はテスト
4. スコープに `auth/spreadsheets` と `auth/userinfo.email` を追加
5. 選考メンバーをテストユーザーに登録する。登録していない人はサインインできない
6. 認証情報 → OAuth クライアントID → ウェブアプリケーション
   - 承認済み JavaScript 生成元に `http://localhost:8917` と公開先のオリジンを登録
   - オリジンのみ。パスや末尾のスラッシュは書けない
   - リダイレクト URI は不要

### タブの1行目

このあとの4つのタブは、1行目に列名を書きます。アプリは列名で列を探すので、`id` のほかは並べ替えても、ほかの列を足しても構いません。

Ratings、Tags、States は A 列を `id` にします。アプリが行ごとの ID を書き込みます。
アプリは行を直す前に ID が一致するかを確かめます。一致しなければ ID で行を探します。
`id` が空の行は直さず、新しい行を足します。

### Ratings タブ

回答シートに `Ratings` という名前のタブを作ります。

| 列名 | 内容 | 例 |
|---|---|---|
| `id` | アプリが書き込む ID。A 列に置く | |
| `created_at` | 最初に書いた時刻 | `2026-09-01T03:20:11.123Z` |
| `updated_at` | 最後に書いた時刻 | `2026-09-02T10:05:40.456Z` |
| `email` | レビュアー | `reviewer@example.com` |
| `proposal_row` | 対象行。回答シートの行番号 | `5` |
| `score` | 点数 | `4` |
| `comment` | コメント | 自由記述 |

同じ人が同じプロポーザルを採点し直すと、その人の行を上書きします。

### Tags タブ

回答シートに `Tags` という名前のタブを作ります。

| 列名 | 内容 | 例 |
|---|---|---|
| `id` | アプリが書き込む ID。A 列に置く | |
| `created_at` | 最初に書いた時刻 | `2026-09-01T03:20:11.123Z` |
| `updated_at` | 最後に書いた時刻 | `2026-09-02T10:05:40.456Z` |
| `email` | 編集した人 | `reviewer@example.com` |
| `proposal_row` | 対象行 | `5` |
| `tags` | タグ | `core, 要デモ確認` |

タグを直すと、そのプロポーザルの行を上書きします。

### States タブ

回答シートに `States` という名前のタブを作ります。

| 列名 | 内容 | 例 |
|---|---|---|
| `id` | アプリが書き込む ID。A 列に置く | |
| `created_at` | 最初に書いた時刻 | `2026-09-01T03:20:11.123Z` |
| `updated_at` | 最後に書いた時刻 | `2026-09-02T10:05:40.456Z` |
| `email` | 採択者 | `reviewer@example.com` |
| `proposal_row` | 対象行 | `5` |
| `state` | 状態 | `soft accepted` |

状態を変えると、そのプロポーザルの行を上書きします。

| 状態 | 意味 |
| --- | --- |
| `submitted` | 未選考 |
| `soft accepted` | 選考中の採択 |
| `soft waitlisted` | 選考中の補欠 |
| `soft rejected` | 選考中の不採択 |
| `accepted` | 確定した採択 |
| `waitlisted` | 確定した補欠 |
| `rejected` | 確定した不採択。画面には not accepted と出る |

### Mails タブ

回答シートに `Mails` という名前のタブを作ります。メールの文面をここに置きます。

| 列名 | 内容 |
|---|---|
| `name` | 名前 |
| `subject` | 件名 |
| `body` | 本文 |

メール画面でテンプレートと状態を選ぶと、その状態のプロポーザルに向けた文面が出ます。

#### 変数

- `{Title:}`
- `{Talk or Showcase:}`

#### 条件付きの行

書いた発表スタイルと一致するプロポーザルにだけ残ります。

- `{Talk:}` `{Showcase:}`: 1行
- `{Talk:` `{Showcase:` 〜 `}`: 複数行

## 公開する

GitHub Pages を main で有効にします。ビルドステップはありません。
公開先のオリジンを OAuth の承認済み生成元に登録するのを忘れないでください。

`https://<公開先>/#<シートID>` の形式でリンクを配布してください。

## 謝辞

[rubycentral/cfp-app](https://github.com/rubycentral/cfp-app) のプロポーザル選考機能を Funicular で再実装したものです。
