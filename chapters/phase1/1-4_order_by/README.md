# 1-4 ORDER BY と LIMIT / OFFSET

## 学習目標

- ORDER BY で、1 つまたは複数のキーで並べ替えられる
- NULL の並び順（既定と、NULLS FIRST / NULLS LAST）を説明できる
- LIMIT / OFFSET で件数を絞り、ページ分けできる
- ORDER BY なしの LIMIT や、同じ値が並ぶときの並べ替えが「結果の決まらない SQL」になることを説明できる
- FETCH FIRST ... WITH TIES で、同じ値の行をまとめて取り出せる

## 1. ORDER BY の基本

`ORDER BY 並べ替えのキー` で、結果の行を並べ替えます。

- `ASC` は昇順（小さい順）、`DESC` は降順（大きい順）です。
- 何も書かなければ ASC です。

```sql
SELECT id, name FROM categories ORDER BY name DESC;
```

実行結果:

```
 id |    name    
----+------------
  9 | 飲料
  8 | 食品
 10 | 菓子
  6 | 書籍
  7 | 技術書
  1 | 家電
  4 | マウス
  5 | ケーブル
  3 | キーボード
  2 | PC周辺機器
(10 rows)
```

- 文字列の並び順は、照合順序（collation）で決まります。
  - 公式ドキュメントでは、照合順序を "sort order and character classification behavior of data" を指定するものと説明しています。
  - 特に指定しなければ、DB に設定された照合順序が使われます。shop DB は `en_US.utf8` です（0-2 の `\l` の Collate 列）。
  - 上の結果では、「飲料」「食品」「菓子」「書籍」… の順になっていて、読みの順（五十音順）とは一致していません。漢字を含む名前を並べ替えても、読みの順になるとは期待しないでください。
- ORDER BY を付けない場合、行の順序は決まっていません（1-1）。順序が必要な結果には、必ず ORDER BY を付けます。

## 2. 複数のキーで並べ替える

キーをカンマで区切って並べると、前のキーで同じ値になった行どうしを、後ろのキーで並べ替えます。ASC / DESC は、キーごとに指定します。

```sql
SELECT id, name, parent_id FROM categories ORDER BY parent_id DESC, id;
```

実行結果:

```
 id |    name    | parent_id 
----+------------+-----------
  1 | 家電       |    (null)
  6 | 書籍       |    (null)
  8 | 食品       |    (null)
  9 | 飲料       |         8
 10 | 菓子       |         8
  7 | 技術書     |         6
  3 | キーボード |         2
  4 | マウス     |         2
  5 | ケーブル   |         2
  2 | PC周辺機器 |         1
(10 rows)
```

- `parent_id DESC, id` は、`parent_id DESC, id ASC` という意味です。
- parent_id が同じ 2 の行（id 3・4・5）は、id の昇順に並んでいます。
- parent_id が NULL の行が先頭に来ている理由は、次の 3 節で説明します。

## 3. NULL の並び順

NULL は、**既定では NULL でない値よりも大きいものとして**並べられます。つまり、既定の並び順は次のとおりです。

| 並べ方 | NULL の位置（既定） |
|---|---|
| ASC（昇順） | 最後（NULLS LAST） |
| DESC（降順） | 最初（NULLS FIRST） |

`NULLS FIRST` / `NULLS LAST` を付けると、NULL の位置を指定できます。

```sql
SELECT id, name, parent_id FROM categories ORDER BY parent_id NULLS FIRST, id;
```

実行結果:

```
 id |    name    | parent_id 
----+------------+-----------
  1 | 家電       |    (null)
  6 | 書籍       |    (null)
  8 | 食品       |    (null)
  2 | PC周辺機器 |         1
  3 | キーボード |         2
  4 | マウス     |         2
  5 | ケーブル   |         2
  7 | 技術書     |         6
  9 | 飲料       |         8
 10 | 菓子       |         8
(10 rows)
```

## 4. 別名や列の番号で並べ替える

SELECT に書いた列の別名や、列の番号（1 から数える）でも並べ替えられます。

```sql
SELECT name, id * 100 AS 表示順 FROM categories ORDER BY 表示順 DESC LIMIT 3;
```

実行結果:

```
 name | 表示順 
------+--------
 菓子 |   1000
 飲料 |    900
 食品 |    800
(3 rows)
```

ただし、別名は**単独で**書く必要があります。別名を式の中で使うとエラーになります。

```sql
SELECT name, id * 100 AS 表示順 FROM categories ORDER BY 表示順 + 1;
```

実行結果:

```
ERROR:  column "表示順" does not exist
LINE 1: ...name, id * 100 AS 表示順 FROM categories ORDER BY 表示順 + 1...
                                                             ^
HINT:  Perhaps you meant to reference the column "categories.id".
```

列の番号（`ORDER BY 2`）は、SELECT の列を入れ替えると並び順が変わってしまうので、残しておく SQL では列名か別名を使うほうが安全です。

## 5. LIMIT / OFFSET

| 句 | 意味 |
|---|---|
| `LIMIT n` | 最大 n 行まで返す（元の行が少なければ、それより少ない） |
| `OFFSET m` | 先頭から m 行を飛ばしてから返す |

両方を書くと、OFFSET の分を飛ばしてから、LIMIT の件数を数えます。

```sql
SELECT id, ordered_at FROM orders ORDER BY ordered_at DESC LIMIT 3;
```

実行結果:

```
 id |       ordered_at       
----+------------------------
 60 | 2026-06-29 10:15:00+09
 59 | 2026-06-23 21:50:00+09
 58 | 2026-06-18 18:30:00+09
(3 rows)
```

```sql
SELECT id, ordered_at FROM orders ORDER BY ordered_at DESC LIMIT 3 OFFSET 3;
```

実行結果:

```
 id |       ordered_at       
----+------------------------
 57 | 2026-06-12 09:40:00+09
 56 | 2026-06-07 20:10:00+09
 55 | 2026-06-01 12:05:00+09
(3 rows)
```

- 1 つ目が最新の 3 件、2 つ目がその次の 3 件です。1 ページ 3 件のページ分けなら、それぞれ 1 ページ目と 2 ページ目にあたります。
- 公式ドキュメントでは、LIMIT と OFFSET は "PostgreSQL-specific syntax, also used by MySQL" と説明されています。
- 標準 SQL（SQL:2008）では、同じことを `OFFSET ... FETCH FIRST ...` で書きます（7 節）。
- OFFSET で飛ばす行も、サーバーの中では計算されています。公式ドキュメントでは、大きな OFFSET は効率が悪くなりうる、と注意されています（Phase 8 で扱います）。

## 6. LIMIT には「一意に決まる」ORDER BY を付ける

公式ドキュメントでは、LIMIT について次のように説明しています。

> When using `LIMIT`, it is important to use an `ORDER BY` clause that constrains the result rows into a unique order. Otherwise you will get an unpredictable subset of the query's rows.

注意点は 2 つあります。

- **ORDER BY を付けない LIMIT**
  - どの行が返るかは決まっていません。
  - 公式ドキュメントでは、LIMIT や OFFSET の値によって実行計画が変わり、返る行の順序も変わりうると説明されています。そのため、ページを変えたときに行が重複したり、抜けたりします。
- **ORDER BY のキーに同じ値が並ぶ場合**
  - 同じ値の行どうしの順序は決まりません。
  - ちょうど境界（5 件目と 6 件目など）で同じ値が並んでいると、どちらの行が返るかが決まりません。
  - 対策として、id のように重複しない列を**最後のキー**に加えます（演習 Q1-4-06）。

## 7. FETCH FIRST と WITH TIES

標準 SQL の書き方では、`FETCH FIRST n ROWS ONLY` が `LIMIT n` にあたります。

```sql
SELECT id, ordered_at FROM orders ORDER BY ordered_at DESC FETCH FIRST 3 ROWS ONLY;
```

実行結果:

```
 id |       ordered_at       
----+------------------------
 60 | 2026-06-29 10:15:00+09
 59 | 2026-06-23 21:50:00+09
 58 | 2026-06-18 18:30:00+09
(3 rows)
```

`ONLY` の代わりに `WITH TIES` を書くと、n 件目と ORDER BY のキーが同じ値の行も、まとめて返します。WITH TIES を使うときは、ORDER BY が必須です。

```sql
SELECT id, name, parent_id FROM categories ORDER BY parent_id FETCH FIRST 2 ROWS WITH TIES;
```

実行結果:

```
 id |    name    | parent_id 
----+------------+-----------
  2 | PC周辺機器 |         1
  4 | マウス     |         2
  3 | キーボード |         2
  5 | ケーブル   |         2
(4 rows)
```

- 2 件目（parent_id が 2）と同じ parent_id の行も含まれるので、4 行が返ります。

## まとめ

- ORDER BY の既定は ASC。キーはカンマで複数指定でき、ASC / DESC はキーごとに付ける
- NULL は既定で最も大きい値として扱われる（ASC では最後、DESC では最初）。NULLS FIRST / LAST で変えられる
- 別名や列の番号でも並べ替えられる。ただし別名は式の中では使えない
- LIMIT / OFFSET（PostgreSQL 固有の構文で、MySQL でも使われる）で件数を絞る。標準 SQL では OFFSET ... FETCH FIRST ...
- LIMIT には、行の順序が一意に決まる ORDER BY を付ける。同じ値が並ぶなら、id などを最後のキーに加える
- 同じ値の行をまとめて含めたいときは FETCH FIRST ... WITH TIES

## 参照した公式ドキュメント

- Collation Support（照合順序、既定は DB の設定）
  https://www.postgresql.org/docs/18/collation.html
- Sorting Rows（ASC / DESC、NULLS FIRST / LAST とその既定、複数のキー、別名や列番号の利用と制限）
  https://www.postgresql.org/docs/18/queries-order.html
- LIMIT and OFFSET（LIMIT には一意な順序の ORDER BY を付ける、実行計画と行の順序、大きな OFFSET）
  https://www.postgresql.org/docs/18/queries-limit.html
- SELECT（FETCH FIRST と WITH TIES、互換性の節の「LIMIT and OFFSET」）
  https://www.postgresql.org/docs/18/sql-select.html

shop DB の照合順序が en_US.utf8 であることは、0-2 の `\l` の実行結果で確認したものです。照合順序の仕組みの詳細は、この教材では扱いません。
