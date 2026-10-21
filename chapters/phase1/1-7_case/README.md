# 1-7 CASE 式

## 学習目標

- 検索 CASE と単純 CASE を使い分けて、条件によって値を切り替えられる
- ELSE を省略したとき、どの条件にも合わない行が NULL になることを説明できる
- 条件が上から順に評価されることを踏まえて、分岐の順序を正しく書ける
- 分岐の結果の型をそろえる必要があることを説明できる
- ORDER BY の中で CASE を使って、独自の並び順を作れる

## 1. 検索 CASE

```sql
CASE WHEN 条件1 THEN 結果1
     WHEN 条件2 THEN 結果2
     ...
     ELSE それ以外の結果
END
```

- 条件は**上から順に**評価され、最初に true になった WHEN の結果が CASE 全体の値になります。
- どの条件も true にならなければ ELSE の結果になり、ELSE がなければ NULL になります。
- CASE は「式」なので、SELECT の列、WHERE、ORDER BY など、値を書ける場所ならどこにでも書けます。

```sql
SELECT id, name, parent_id,
       CASE WHEN parent_id IS NULL THEN '最上位'
            WHEN parent_id IN (1, 6, 8) THEN '第 2 階層'
            ELSE '第 3 階層'
       END AS 階層
FROM categories;
```

実行結果:

```
 id |    name    | parent_id |   階層    
----+------------+-----------+-----------
  1 | 家電       |    (null) | 最上位
  2 | PC周辺機器 |         1 | 第 2 階層
  3 | キーボード |         2 | 第 3 階層
  4 | マウス     |         2 | 第 3 階層
  5 | ケーブル   |         2 | 第 3 階層
  6 | 書籍       |    (null) | 最上位
  7 | 技術書     |         6 | 第 2 階層
  8 | 食品       |    (null) | 最上位
  9 | 飲料       |         8 | 第 2 階層
 10 | 菓子       |         8 | 第 2 階層
(10 rows)
```

- 長い CASE は、WHEN ごとに改行して書くと読みやすくなります。
  - SQL では、改行は空白と同じ区切りとして扱われ、1 つのコマンドは `;` で終わります。上の SQL のように途中で改行しても、`;` までが 1 文です（公式ドキュメント「Lexical Structure」）。
- A5M2 の SQL エディタは、複数の SQL を `;` などの区切り文字で分けます（A5M2 のヘルプ「SQL の実行」）。
  - 改行を含む 1 文も、途中の行にカーソルを置いて `Ctrl+Enter` を押せば、1 文全体が実行されます。
  - 実機で確認した結果（2026-09-26、A5M2 2.21.2）: Q1-7-01 の 6 行の SQL を空のエディタに貼り付け、3 行目（`WHEN price >= 1000` の行）にカーソルを置いて `Ctrl+Enter` を押しました。3 列 30 行が表示され、answers.md の結果と一致しました。

## 2. 単純 CASE

```sql
CASE 式
    WHEN 値1 THEN 結果1
    WHEN 値2 THEN 結果2
    ...
    ELSE それ以外の結果
END
```

- 最初の式を計算し、それを各 WHEN の値と `=` で比べて、最初に一致した WHEN の結果を返します。
- 公式ドキュメントでは、C 言語の switch 文に似ていると説明されています。
- 1 つの列の値ごとに結果を変えたいときに、検索 CASE より短く書けます。

```sql
SELECT id, name,
       CASE parent_id WHEN 1 THEN '家電の下'
                      WHEN 6 THEN '書籍の下'
                      WHEN 8 THEN '食品の下'
                      ELSE 'その他'
       END AS 親カテゴリ
FROM categories;
```

実行結果:

```
 id |    name    | 親カテゴリ 
----+------------+------------
  1 | 家電       | その他
  2 | PC周辺機器 | 家電の下
  3 | キーボード | その他
  4 | マウス     | その他
  5 | ケーブル   | その他
  6 | 書籍       | その他
  7 | 技術書     | 書籍の下
  8 | 食品       | その他
  9 | 飲料       | 食品の下
 10 | 菓子       | 食品の下
(10 rows)
```

**単純 CASE では NULL を判定できません。** 比較に `=` を使うので、`WHEN NULL` と書いても、`値 = NULL` は NULL（不明）になり、一致しません（1-3）。上の結果でも、parent_id が NULL の行は「その他」になっています。NULL を判定したいときは、検索 CASE で `WHEN 列 IS NULL` と書きます。

## 3. ELSE を省略したとき

ELSE を省略すると、どの条件にも合わない行は NULL になります。

```sql
SELECT id, name, CASE WHEN parent_id = 2 THEN 'PC周辺機器の下' END AS 区分 FROM categories;
```

実行結果:

```
 id |    name    |      区分      
----+------------+----------------
  1 | 家電       | (null)
  2 | PC周辺機器 | (null)
  3 | キーボード | PC周辺機器の下
  4 | マウス     | PC周辺機器の下
  5 | ケーブル   | PC周辺機器の下
  6 | 書籍       | (null)
  7 | 技術書     | (null)
  8 | 食品       | (null)
  9 | 飲料       | (null)
 10 | 菓子       | (null)
(10 rows)
```

ELSE を省略するのは、「条件に合わない場合は NULL」が本当に意図どおりのときだけにしてください。表示用の区分なら、ELSE を書いて「その他」などを明示するほうが、読み手にも伝わります。

## 4. 条件を評価する順序

最初に true になった WHEN で決まるので、**範囲の条件は、狭い（厳しい）ものから順に**書きます。

たとえば「5000 以上なら 高」「1000 以上なら 中」と分けたいときは、次の順に書きます。

```sql
CASE WHEN price >= 5000 THEN '高'
     WHEN price >= 1000 THEN '中'
     ELSE '低'
END
```

逆の順に書くと、5000 以上の値も先に `price >= 1000` に当てはまり、「高」が 1 件も出なくなります（演習 Q1-7-07）。

## 5. 分岐の結果の型

公式ドキュメントでは、CASE について "The data types of all the result expressions must be convertible to a single output type" と説明されています。型の決まり方は、次のとおりです。

- 型を指定していない文字列の定数（unknown 型）は、ほかの分岐の型に合わせて解釈されます。
- 数値の列と文字列の定数を混ぜると、文字列の定数を数値として解釈しようとします。数値として解釈できない文字列なら、エラーになります。

```sql
SELECT id, CASE WHEN parent_id IS NULL THEN 'なし' ELSE parent_id END AS 親 FROM categories;
```

実行結果:

```
ERROR:  invalid input syntax for type bigint: "なし"
LINE 1: SELECT id, CASE WHEN parent_id IS NULL THEN 'なし' ELSE pare...
                                                    ^
```

parent_id が bigint なので、`'なし'` も bigint として解釈しようとして、エラーになりました。文字列にそろえるには、`parent_id::text` のように数値の側を変換します（演習 Q1-7-09）。

## 6. ORDER BY の中で使う CASE

CASE を ORDER BY に書くと、アルファベット順や数値の順ではない、**業務上の順序**で並べられます。

```sql
SELECT id, name
FROM categories
ORDER BY CASE name WHEN '食品' THEN 1 WHEN '書籍' THEN 2 WHEN '家電' THEN 3 ELSE 4 END, id;
```

実行結果:

```
 id |    name    
----+------------
  8 | 食品
  6 | 書籍
  1 | 家電
  2 | PC周辺機器
  3 | キーボード
  4 | マウス
  5 | ケーブル
  7 | 技術書
  9 | 飲料
 10 | 菓子
(10 rows)
```

- 食品・書籍・家電の順に並べ、それ以外は後ろに id 順で並べています。
- CASE の値（1〜4）は並べ替えにだけ使われ、結果の列には表示されません。

## まとめ

- 検索 CASE は `CASE WHEN 条件 THEN 結果 ... ELSE 結果 END`。上から順に評価し、最初に true になった結果を返す
- 単純 CASE は `CASE 式 WHEN 値 THEN 結果 ... END`。`=` で比べるので、NULL は判定できない
- ELSE を省略すると、どれにも合わない行は NULL
- 範囲の条件は、狭いものから順に書く
- 分岐の結果の型はそろえる。数値と文字列を混ぜるなら、数値を文字列に変換する
- ORDER BY に CASE を書くと、業務上の順序で並べられる

## 参照した公式ドキュメント

- Conditional Expressions: CASE（検索 CASE と単純 CASE、評価の順序、ELSE の省略、結果の型）
  https://www.postgresql.org/docs/18/functions-conditional.html
- Type Conversion: UNION, CASE, and Related Constructs（結果の型の決まり方、unknown 型の扱い）
  https://www.postgresql.org/docs/18/typeconv-union-case.html
- Lexical Structure（コマンドは `;` で終わること、改行は空白と同じ区切りであること）
  https://www.postgresql.org/docs/18/sql-syntax-lexical.html
- A5:SQL Mk-2 ヘルプ「SQL の実行」（区切り文字、実行モード「キャレット位置」）
  https://a5m2.mmatsubara.com/help/SQLEditor/runSql.ado.html
