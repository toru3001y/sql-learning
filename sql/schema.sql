-- 学習用スキーマ（受注管理）
-- 対象: PostgreSQL 18
-- このファイルは CREATE TABLE と、テーブル・列のコメント（A5M2 の論理名）を含む。作り直しは reset.sql から行う。

-- 顧客
CREATE TABLE customers (
    id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name          text        NOT NULL,
    email         text        NOT NULL UNIQUE,
    prefecture    text        NOT NULL,
    birth_date    date,                                  -- 未登録は NULL
    registered_at timestamptz NOT NULL,
    referrer_id   bigint      REFERENCES customers (id)  -- 紹介者。いなければ NULL
);

-- 商品カテゴリ（親子関係を持つ）
CREATE TABLE categories (
    id        bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name      text   NOT NULL,
    parent_id bigint REFERENCES categories (id)          -- 最上位は NULL
);

-- 商品
CREATE TABLE products (
    id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_id     bigint      NOT NULL REFERENCES categories (id),
    name            text        NOT NULL,
    price           integer     NOT NULL CHECK (price >= 0),   -- 現在の販売価格（円）
    stock           integer     NOT NULL CHECK (stock >= 0),
    released_on     date        NOT NULL,
    discontinued_at timestamptz                                -- 販売中は NULL
);

-- 注文
CREATE TABLE orders (
    id          bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id bigint      NOT NULL REFERENCES customers (id),
    ordered_at  timestamptz NOT NULL,
    status      text        NOT NULL
                CHECK (status IN ('pending', 'shipped', 'delivered', 'cancelled')),
    shipped_at  timestamptz                                    -- 未出荷は NULL
);

-- 注文明細
CREATE TABLE order_items (
    order_id   bigint  NOT NULL REFERENCES orders (id),
    line_no    integer NOT NULL,
    product_id bigint  NOT NULL REFERENCES products (id),
    quantity   integer NOT NULL CHECK (quantity > 0),
    unit_price integer NOT NULL CHECK (unit_price >= 0),       -- 注文時点の単価（円）
    PRIMARY KEY (order_id, line_no)
);

-- 店舗の売上（集計の練習用。Phase 2 から使う。他のテーブルとは関係を持たない）
-- 1 行が 1 回の会計の 1 品目を表す。集計しやすいように、店舗名や分類を文字列で直接持たせている
CREATE TABLE sales (
    id         bigint  GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sold_on    date    NOT NULL,                              -- 売上日
    store      text    NOT NULL,                              -- 店舗名
    staff      text,                                          -- 担当者。オンラインは NULL
    category   text    NOT NULL,                              -- 分類
    item       text    NOT NULL,                              -- 品名
    quantity   integer NOT NULL CHECK (quantity > 0),
    unit_price integer NOT NULL CHECK (unit_price >= 0),      -- 単価（円）
    discount   integer CHECK (discount >= 0),                 -- 値引き額（円）。値引きの記録がなければ NULL
    payment    text    NOT NULL CHECK (payment IN ('cash', 'card', 'qr'))
);

-- 店舗マスタ（Phase 3 から使う。sales とは店舗名で結合する）
-- オンラインは実店舗ではないので含めない。外部キーは付けていない（sales.store が文字列のため）
CREATE TABLE stores (
    id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name       text NOT NULL UNIQUE,                          -- 店舗名（sales.store と同じ表記）
    prefecture text NOT NULL,
    opened_on  date NOT NULL                                  -- 開店日
);

-- 価格帯（Phase 3 から使う。等号以外の条件で結合する練習用）
CREATE TABLE price_ranges (
    id        bigint  GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    label     text    NOT NULL UNIQUE,
    min_price integer NOT NULL,                               -- この価格以上
    max_price integer NOT NULL,                               -- この価格以下
    CHECK (min_price <= max_price)
);

-- 月の一覧（Phase 3 から使う。データのない月を外部結合で補う練習用）
CREATE TABLE months (
    month date PRIMARY KEY                                    -- 月の初日
);

-- 商品の仕様（Phase 7 の 7-5 から使う。カテゴリごとに持つ項目が違うので jsonb で持つ）
CREATE TABLE product_specs (
    product_id bigint PRIMARY KEY REFERENCES products (id),
    specs      jsonb  NOT NULL
);

-- アプリの操作ログ（Phase 7 の 7-5 から使う。イベントの種類ごとに payload の形が違う）
CREATE TABLE app_events (
    id          bigint      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    occurred_at timestamptz NOT NULL,
    event_type  text        NOT NULL,
    payload     jsonb       NOT NULL
);

-- テーブル・列のコメント（A5M2 では、ER 図を割り当てていなければ、これが論理名として表示される）
COMMENT ON TABLE  customers               IS '顧客';
COMMENT ON COLUMN customers.id            IS '顧客ID';
COMMENT ON COLUMN customers.name          IS '氏名';
COMMENT ON COLUMN customers.email         IS 'メールアドレス';
COMMENT ON COLUMN customers.prefecture    IS '都道府県';
COMMENT ON COLUMN customers.birth_date    IS '生年月日';
COMMENT ON COLUMN customers.registered_at IS '登録日時';
COMMENT ON COLUMN customers.referrer_id   IS '紹介者ID';

COMMENT ON TABLE  categories              IS '商品カテゴリ';
COMMENT ON COLUMN categories.id           IS 'カテゴリID';
COMMENT ON COLUMN categories.name         IS 'カテゴリ名';
COMMENT ON COLUMN categories.parent_id    IS '親カテゴリID';

COMMENT ON TABLE  products                 IS '商品';
COMMENT ON COLUMN products.id              IS '商品ID';
COMMENT ON COLUMN products.category_id     IS 'カテゴリID';
COMMENT ON COLUMN products.name            IS '商品名';
COMMENT ON COLUMN products.price           IS '価格';
COMMENT ON COLUMN products.stock           IS '在庫数';
COMMENT ON COLUMN products.released_on     IS '発売日';
COMMENT ON COLUMN products.discontinued_at IS '販売終了日時';

COMMENT ON TABLE  orders             IS '注文';
COMMENT ON COLUMN orders.id          IS '注文ID';
COMMENT ON COLUMN orders.customer_id IS '顧客ID';
COMMENT ON COLUMN orders.ordered_at  IS '注文日時';
COMMENT ON COLUMN orders.status      IS '注文状態';
COMMENT ON COLUMN orders.shipped_at  IS '出荷日時';

COMMENT ON TABLE  order_items            IS '注文明細';
COMMENT ON COLUMN order_items.order_id   IS '注文ID';
COMMENT ON COLUMN order_items.line_no    IS '明細番号';
COMMENT ON COLUMN order_items.product_id IS '商品ID';
COMMENT ON COLUMN order_items.quantity   IS '数量';
COMMENT ON COLUMN order_items.unit_price IS '単価';

COMMENT ON TABLE  sales            IS '店舗売上';
COMMENT ON COLUMN sales.id         IS '売上ID';
COMMENT ON COLUMN sales.sold_on    IS '売上日';
COMMENT ON COLUMN sales.store      IS '店舗名';
COMMENT ON COLUMN sales.staff      IS '担当者';
COMMENT ON COLUMN sales.category   IS '分類';
COMMENT ON COLUMN sales.item       IS '品名';
COMMENT ON COLUMN sales.quantity   IS '数量';
COMMENT ON COLUMN sales.unit_price IS '単価';
COMMENT ON COLUMN sales.discount   IS '値引き額';
COMMENT ON COLUMN sales.payment    IS '支払方法';

COMMENT ON TABLE  stores            IS '店舗';
COMMENT ON COLUMN stores.id         IS '店舗ID';
COMMENT ON COLUMN stores.name       IS '店舗名';
COMMENT ON COLUMN stores.prefecture IS '都道府県';
COMMENT ON COLUMN stores.opened_on  IS '開店日';

COMMENT ON TABLE  price_ranges           IS '価格帯';
COMMENT ON COLUMN price_ranges.id        IS '価格帯ID';
COMMENT ON COLUMN price_ranges.label     IS '価格帯名';
COMMENT ON COLUMN price_ranges.min_price IS '下限価格';
COMMENT ON COLUMN price_ranges.max_price IS '上限価格';

COMMENT ON TABLE  months       IS '月';
COMMENT ON COLUMN months.month IS '月';

COMMENT ON TABLE  product_specs            IS '商品仕様';
COMMENT ON COLUMN product_specs.product_id IS '商品ID';
COMMENT ON COLUMN product_specs.specs      IS '仕様';

COMMENT ON TABLE  app_events             IS '操作ログ';
COMMENT ON COLUMN app_events.id          IS 'イベントID';
COMMENT ON COLUMN app_events.occurred_at IS '発生日時';
COMMENT ON COLUMN app_events.event_type  IS 'イベント種別';
COMMENT ON COLUMN app_events.payload     IS '内容';
