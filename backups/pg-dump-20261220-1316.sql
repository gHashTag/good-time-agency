--
-- PostgreSQL database dump
--

\restrict Dk0UdUZIvjHYK7NM3OnGzyIIfm4yuiknzXPGju8j22K46P65eBTKRuFzuAT9HAG

-- Dumped from database version 16.16 (Ubuntu 16.16-0ubuntu0.24.04.1)
-- Dumped by pg_dump version 16.16 (Ubuntu 16.16-0ubuntu0.24.04.1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: pg_database_owner
--

COMMENT ON SCHEMA public IS '';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: _schema_migrations; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public._schema_migrations (
    name text NOT NULL,
    applied_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public._schema_migrations OWNER TO woody_bot;

--
-- Name: _sqlx_migrations; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public._sqlx_migrations (
    version bigint NOT NULL,
    description text NOT NULL,
    installed_on timestamp with time zone DEFAULT now() NOT NULL,
    success boolean NOT NULL,
    checksum bytea NOT NULL,
    execution_time bigint NOT NULL
);


ALTER TABLE public._sqlx_migrations OWNER TO woody_bot;

--
-- Name: accessories; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.accessories (
    id text NOT NULL,
    name text NOT NULL,
    category text NOT NULL,
    description text,
    price double precision NOT NULL,
    stock integer DEFAULT 0,
    image_url text,
    is_available boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now(),
    video_url text,
    name_en text,
    description_en text,
    category_en text,
    garden_eligible boolean DEFAULT true NOT NULL
);


ALTER TABLE public.accessories OWNER TO woody_bot;

--
-- Name: accessory_sets; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.accessory_sets (
    id text NOT NULL,
    name text NOT NULL,
    description text,
    icon text,
    accessories text[],
    total_price double precision,
    discount_percent double precision DEFAULT 0,
    is_available boolean DEFAULT true,
    image_url text,
    is_deal_of_day boolean DEFAULT false,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now(),
    name_en text,
    description_en text,
    video_url text,
    garden_eligible boolean DEFAULT true NOT NULL
);


ALTER TABLE public.accessory_sets OWNER TO woody_bot;

--
-- Name: achievements; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.achievements (
    id character varying(50) NOT NULL,
    name character varying(100) NOT NULL,
    description text DEFAULT ''::text NOT NULL,
    icon character varying(10) DEFAULT ''::character varying NOT NULL,
    xp_reward integer DEFAULT 0 NOT NULL,
    requirement text DEFAULT ''::text NOT NULL,
    category character varying(50) DEFAULT 'general'::character varying NOT NULL
);


ALTER TABLE public.achievements OWNER TO woody_bot;

--
-- Name: admin_audit; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.admin_audit (
    id bigint NOT NULL,
    ts timestamp with time zone DEFAULT now() NOT NULL,
    actor text NOT NULL,
    action text NOT NULL,
    target text DEFAULT ''::text NOT NULL,
    before_state text DEFAULT ''::text NOT NULL,
    after_state text DEFAULT ''::text NOT NULL,
    result text DEFAULT 'success'::text NOT NULL,
    channels text DEFAULT ''::text NOT NULL,
    ip text DEFAULT ''::text NOT NULL
);


ALTER TABLE public.admin_audit OWNER TO woody_bot;

--
-- Name: admin_audit_id_seq; Type: SEQUENCE; Schema: public; Owner: woody_bot
--

CREATE SEQUENCE public.admin_audit_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.admin_audit_id_seq OWNER TO woody_bot;

--
-- Name: admin_audit_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: woody_bot
--

ALTER SEQUENCE public.admin_audit_id_seq OWNED BY public.admin_audit.id;


--
-- Name: admin_tasks; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.admin_tasks (
    id bigint NOT NULL,
    task_text text NOT NULL,
    status character varying(32) DEFAULT 'pending'::character varying NOT NULL,
    admin_telegram_id bigint NOT NULL,
    admin_username text DEFAULT ''::text NOT NULL,
    plan text,
    patch text,
    test_result text,
    deploy_status character varying(32),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.admin_tasks OWNER TO woody_bot;

--
-- Name: admin_tasks_id_seq; Type: SEQUENCE; Schema: public; Owner: woody_bot
--

CREATE SEQUENCE public.admin_tasks_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.admin_tasks_id_seq OWNER TO woody_bot;

--
-- Name: admin_tasks_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: woody_bot
--

ALTER SEQUENCE public.admin_tasks_id_seq OWNED BY public.admin_tasks.id;


--
-- Name: ar_mark_collections; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.ar_mark_collections (
    id text NOT NULL,
    telegram_id bigint NOT NULL,
    ar_mark_id text NOT NULL,
    collected_at timestamp without time zone DEFAULT now(),
    collect_lat real,
    collect_lon real,
    distance_meters real,
    bonus_awarded integer DEFAULT 0
);


ALTER TABLE public.ar_mark_collections OWNER TO woody_bot;

--
-- Name: ar_marks_daily; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.ar_marks_daily (
    id text NOT NULL,
    quest_place_id text NOT NULL,
    mark_date date NOT NULL,
    bonus_points integer DEFAULT 50,
    created_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.ar_marks_daily OWNER TO woody_bot;

--
-- Name: bike_service_records; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.bike_service_records (
    id character varying(36) NOT NULL,
    bike_unit_id character varying(36) NOT NULL,
    service_type text NOT NULL,
    current_km integer,
    last_service_km integer,
    interval_km integer,
    next_km integer,
    status text NOT NULL,
    recorded_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.bike_service_records OWNER TO woody_bot;

--
-- Name: bike_units; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.bike_units (
    id character varying(36) DEFAULT (gen_random_uuid())::text NOT NULL,
    bike_id character varying(36) NOT NULL,
    unit_code text NOT NULL,
    model_year integer,
    color text,
    km_since_purchase integer,
    status text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT bike_units_km_non_negative CHECK (((km_since_purchase IS NULL) OR (km_since_purchase >= 0))),
    CONSTRAINT bike_units_status_check CHECK ((status = ANY (ARRAY['available'::text, 'rented'::text, 'service'::text, 'retired'::text])))
);


ALTER TABLE public.bike_units OWNER TO woody_bot;

--
-- Name: bikes; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.bikes (
    id character varying(36) DEFAULT (gen_random_uuid())::text NOT NULL,
    key text NOT NULL,
    brand text NOT NULL,
    model text NOT NULL,
    variant_label text,
    class text NOT NULL,
    body text NOT NULL,
    displacement_cc integer NOT NULL,
    base_rate_thb_day double precision,
    deposit_thb double precision,
    monthly_low_season_thb double precision,
    sale_price_thb double precision,
    offered boolean DEFAULT true NOT NULL,
    description_ru text,
    description_en text,
    image_url text,
    sort_order integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT bikes_base_rate_positive CHECK (((base_rate_thb_day IS NULL) OR (base_rate_thb_day > (0)::double precision))),
    CONSTRAINT bikes_class_check CHECK ((class = ANY (ARRAY['scooter'::text, 'motorcycle'::text]))),
    CONSTRAINT bikes_deposit_positive CHECK (((deposit_thb IS NULL) OR (deposit_thb > (0)::double precision))),
    CONSTRAINT bikes_displacement_positive CHECK ((displacement_cc > 0)),
    CONSTRAINT bikes_monthly_positive CHECK (((monthly_low_season_thb IS NULL) OR (monthly_low_season_thb > (0)::double precision))),
    CONSTRAINT bikes_sale_price_positive CHECK (((sale_price_thb IS NULL) OR (sale_price_thb > (0)::double precision)))
);


ALTER TABLE public.bikes OWNER TO woody_bot;

--
-- Name: block_history; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.block_history (
    id bigint NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    telegram_id bigint NOT NULL,
    action text NOT NULL,
    reason text,
    actor_admin_id bigint
);


ALTER TABLE public.block_history OWNER TO woody_bot;

--
-- Name: block_history_id_seq; Type: SEQUENCE; Schema: public; Owner: woody_bot
--

CREATE SEQUENCE public.block_history_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.block_history_id_seq OWNER TO woody_bot;

--
-- Name: block_history_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: woody_bot
--

ALTER SEQUENCE public.block_history_id_seq OWNED BY public.block_history.id;


--
-- Name: bonus_transactions; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.bonus_transactions (
    id character varying(36) NOT NULL,
    telegram_id bigint NOT NULL,
    amount double precision NOT NULL,
    tx_type character varying(50) NOT NULL,
    description text,
    related_order_id character varying(36),
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.bonus_transactions OWNER TO woody_bot;

--
-- Name: cart_items; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.cart_items (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    cart_id uuid NOT NULL,
    kind text NOT NULL,
    catalog_id text NOT NULL,
    quantity integer NOT NULL,
    unit_price double precision NOT NULL,
    name text NOT NULL,
    image_url text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    rental_start date,
    rental_end date,
    CONSTRAINT cart_items_kind CHECK ((kind = ANY (ARRAY['strain'::text, 'set'::text, 'accessory'::text, 'tea'::text, 'bike_rental'::text]))),
    CONSTRAINT cart_items_quantity_check CHECK ((quantity > 0)),
    CONSTRAINT cart_items_rental_dates CHECK ((((rental_start IS NULL) AND (rental_end IS NULL)) OR ((rental_start IS NOT NULL) AND (rental_end IS NOT NULL) AND (rental_end >= rental_start)))),
    CONSTRAINT cart_items_unit_price_check CHECK ((unit_price >= (0)::double precision))
);


ALTER TABLE public.cart_items OWNER TO woody_bot;

--
-- Name: carts; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.carts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    telegram_id bigint NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    expires_at timestamp with time zone DEFAULT (now() + '30 days'::interval) NOT NULL,
    reminder_sent_at timestamp with time zone,
    reminder_count integer DEFAULT 0 NOT NULL,
    reminder_variant text DEFAULT 'v1'::text NOT NULL,
    start_param text,
    first_reminder_sent_at timestamp with time zone
);


ALTER TABLE public.carts OWNER TO woody_bot;

--
-- Name: class_discounts; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.class_discounts (
    class text NOT NULL,
    discount double precision NOT NULL,
    CONSTRAINT class_discounts_class_check CHECK ((class = ANY (ARRAY['scooter'::text, 'motorcycle'::text]))),
    CONSTRAINT class_discounts_discount_check CHECK (((discount >= (0)::double precision) AND (discount < (1)::double precision)))
);


ALTER TABLE public.class_discounts OWNER TO woody_bot;

--
-- Name: client_error_logs; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.client_error_logs (
    id bigint NOT NULL,
    source character varying(20) DEFAULT 'unknown'::character varying NOT NULL,
    message_hash character varying(64) NOT NULL,
    message text NOT NULL,
    stack text,
    url_path character varying(500),
    user_agent character varying(500),
    telegram_id bigint,
    occurred_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT client_error_logs_source CHECK (((source)::text = ANY (ARRAY[('wasm'::character varying)::text, ('android'::character varying)::text, ('ios'::character varying)::text, ('unknown'::character varying)::text])))
);


ALTER TABLE public.client_error_logs OWNER TO woody_bot;

--
-- Name: client_error_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: woody_bot
--

ALTER TABLE public.client_error_logs ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.client_error_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: client_event_logs; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.client_event_logs (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    event text NOT NULL,
    detail text,
    url_path text,
    telegram_id bigint,
    occurred_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.client_event_logs OWNER TO woody_bot;

--
-- Name: delivery_zones; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.delivery_zones (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    name_en text,
    fee double precision DEFAULT 0 NOT NULL,
    min_order double precision DEFAULT 0 NOT NULL,
    eta_min integer DEFAULT 30 NOT NULL,
    eta_max integer DEFAULT 60 NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    sort_order integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT delivery_zones_eta_max_check CHECK ((eta_max >= 0)),
    CONSTRAINT delivery_zones_eta_min_check CHECK ((eta_min >= 0)),
    CONSTRAINT delivery_zones_fee_check CHECK ((fee >= (0)::double precision)),
    CONSTRAINT delivery_zones_min_order_check CHECK ((min_order >= (0)::double precision))
);


ALTER TABLE public.delivery_zones OWNER TO woody_bot;

--
-- Name: engagement_log; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.engagement_log (
    id integer NOT NULL,
    telegram_id bigint NOT NULL,
    type text NOT NULL,
    reference_id text,
    sent_at timestamp without time zone DEFAULT now(),
    response text
);


ALTER TABLE public.engagement_log OWNER TO woody_bot;

--
-- Name: engagement_log_id_seq; Type: SEQUENCE; Schema: public; Owner: woody_bot
--

CREATE SEQUENCE public.engagement_log_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.engagement_log_id_seq OWNER TO woody_bot;

--
-- Name: engagement_log_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: woody_bot
--

ALTER SEQUENCE public.engagement_log_id_seq OWNED BY public.engagement_log.id;


--
-- Name: event_bookings; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.event_bookings (
    id character varying(36) DEFAULT gen_random_uuid() NOT NULL,
    event_id character varying(36) NOT NULL,
    telegram_id bigint NOT NULL,
    seats integer DEFAULT 1 NOT NULL,
    status character varying(20) DEFAULT 'confirmed'::character varying NOT NULL,
    idempotency_key character varying(100),
    order_id character varying(36),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    stars_paid bigint,
    stars_tx_id character varying(36),
    reminder_sent_at timestamp with time zone,
    username text,
    first_name text,
    CONSTRAINT event_bookings_seats_positive CHECK ((seats > 0)),
    CONSTRAINT event_bookings_stars_paid_non_negative CHECK (((stars_paid IS NULL) OR (stars_paid >= 0))),
    CONSTRAINT event_bookings_status CHECK (((status)::text = ANY ((ARRAY['confirmed'::character varying, 'cancelled'::character varying, 'waitlisted'::character varying, 'pending_confirmation'::character varying])::text[])))
);


ALTER TABLE public.event_bookings OWNER TO woody_bot;

--
-- Name: event_comments; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.event_comments (
    id bigint NOT NULL,
    event_id character varying(36) NOT NULL,
    telegram_id bigint NOT NULL,
    username text DEFAULT ''::text NOT NULL,
    comment text NOT NULL,
    parent_comment_id bigint,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.event_comments OWNER TO woody_bot;

--
-- Name: event_comments_id_seq; Type: SEQUENCE; Schema: public; Owner: woody_bot
--

CREATE SEQUENCE public.event_comments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.event_comments_id_seq OWNER TO woody_bot;

--
-- Name: event_comments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: woody_bot
--

ALTER SEQUENCE public.event_comments_id_seq OWNED BY public.event_comments.id;


--
-- Name: event_photos; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.event_photos (
    id character varying(36) DEFAULT gen_random_uuid() NOT NULL,
    event_id character varying(36) NOT NULL,
    url character varying(2048) NOT NULL,
    display_order integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT event_photos_url_not_empty CHECK (((url)::text <> ''::text))
);


ALTER TABLE public.event_photos OWNER TO woody_bot;

--
-- Name: event_quests; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.event_quests (
    id character varying(36) DEFAULT gen_random_uuid() NOT NULL,
    event_id character varying(36) NOT NULL,
    quest_name character varying(200) NOT NULL,
    quest_name_en character varying(200),
    checkpoint_order integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.event_quests OWNER TO woody_bot;

--
-- Name: events; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.events (
    id character varying(36) DEFAULT gen_random_uuid() NOT NULL,
    title character varying(200) NOT NULL,
    title_en character varying(200),
    description text,
    description_en text,
    starts_at timestamp with time zone NOT NULL,
    ends_at timestamp with time zone,
    location_text character varying(300),
    image_url character varying(2048),
    max_seats integer,
    price_baht numeric(12,2),
    is_public boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    price_stars bigint,
    video_url character varying(2048),
    is_secret boolean DEFAULT false NOT NULL,
    confirmation_required boolean DEFAULT false NOT NULL,
    hidden_location boolean DEFAULT false NOT NULL,
    location_lat double precision,
    location_lon double precision,
    place_id character varying(36),
    title_he character varying(200),
    description_he text,
    CONSTRAINT events_max_seats_non_negative CHECK (((max_seats IS NULL) OR (max_seats >= 0))),
    CONSTRAINT events_price_non_negative CHECK (((price_baht IS NULL) OR (price_baht >= (0)::numeric)))
);


ALTER TABLE public.events OWNER TO woody_bot;

--
-- Name: game_config; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.game_config (
    id text DEFAULT 'main'::text NOT NULL,
    is_enabled boolean DEFAULT true,
    reward_discount_percent integer DEFAULT 10,
    reward_bonus_points integer DEFAULT 100,
    reward_expiration_days integer DEFAULT 7,
    stages_config jsonb,
    updated_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.game_config OWNER TO woody_bot;

--
-- Name: game_high_scores; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.game_high_scores (
    telegram_id bigint NOT NULL,
    high_score integer DEFAULT 0 NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    display_name text DEFAULT 'Player'::text NOT NULL
);


ALTER TABLE public.game_high_scores OWNER TO woody_bot;

--
-- Name: garden_config; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.garden_config (
    id integer DEFAULT 1 NOT NULL,
    is_enabled boolean DEFAULT true NOT NULL,
    reward_discount_percent integer DEFAULT 10 NOT NULL,
    reward_bonus_points integer DEFAULT 100 NOT NULL,
    reward_expiration_days integer DEFAULT 7 NOT NULL,
    updated_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.garden_config OWNER TO woody_bot;

--
-- Name: garden_plants; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.garden_plants (
    id text NOT NULL,
    user_id text NOT NULL,
    strain_id text NOT NULL,
    strain_name text NOT NULL,
    current_stage character varying(50) DEFAULT 'seed'::character varying NOT NULL,
    planted_at bigint NOT NULL,
    is_completed boolean DEFAULT false NOT NULL,
    harvested_at bigint,
    reward_claimed boolean DEFAULT false NOT NULL,
    water_count integer DEFAULT 0 NOT NULL,
    last_watered_at bigint,
    created_at timestamp with time zone DEFAULT now(),
    target_catalog character varying(20),
    target_product_id text,
    target_name text,
    target_image_url text,
    updated_at timestamp with time zone DEFAULT now(),
    reminder_sent_at bigint,
    streak integer DEFAULT 0 NOT NULL,
    max_streak integer DEFAULT 0 NOT NULL,
    streak_last_watered_at bigint,
    streak_broken_at bigint
);


ALTER TABLE public.garden_plants OWNER TO woody_bot;

--
-- Name: garden_rewards; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.garden_rewards (
    id text NOT NULL,
    plant_id text NOT NULL,
    user_id text NOT NULL,
    strain_id text NOT NULL,
    strain_name text NOT NULL,
    discount_percent integer DEFAULT 10 NOT NULL,
    bonus_points integer DEFAULT 100 NOT NULL,
    expires_at bigint NOT NULL,
    is_used boolean DEFAULT false NOT NULL,
    created_at bigint NOT NULL,
    target_catalog character varying(20),
    target_product_id text,
    scope character varying(20) DEFAULT 'cart'::character varying NOT NULL,
    expiry_nudge_sent_at bigint
);


ALTER TABLE public.garden_rewards OWNER TO woody_bot;

--
-- Name: group_fact_posts; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.group_fact_posts (
    id integer NOT NULL,
    content_type text NOT NULL,
    content_hash text NOT NULL,
    strain_id text,
    posted_at timestamp with time zone DEFAULT now(),
    message_id bigint
);


ALTER TABLE public.group_fact_posts OWNER TO woody_bot;

--
-- Name: group_fact_posts_id_seq; Type: SEQUENCE; Schema: public; Owner: woody_bot
--

CREATE SEQUENCE public.group_fact_posts_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.group_fact_posts_id_seq OWNER TO woody_bot;

--
-- Name: group_fact_posts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: woody_bot
--

ALTER SEQUENCE public.group_fact_posts_id_seq OWNED BY public.group_fact_posts.id;


--
-- Name: hunt_checkpoints; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.hunt_checkpoints (
    id text NOT NULL,
    hunt_id text NOT NULL,
    quest_place_id text NOT NULL,
    checkpoint_order integer NOT NULL,
    qr_token text NOT NULL,
    partner_reward_text text DEFAULT ''::text,
    partner_logo_url text DEFAULT ''::text,
    hint_text text DEFAULT ''::text,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT now(),
    name text,
    lat double precision DEFAULT 0 NOT NULL,
    lon double precision DEFAULT 0 NOT NULL
);


ALTER TABLE public.hunt_checkpoints OWNER TO woody_bot;

--
-- Name: lab_certificates; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.lab_certificates (
    id character varying(36) NOT NULL,
    strain_id character varying(36) NOT NULL,
    certificate_url text NOT NULL,
    tested_at date,
    thc_percent double precision,
    cbd_percent double precision,
    uploaded_by_telegram_id bigint,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.lab_certificates OWNER TO woody_bot;

--
-- Name: location_quest_locations; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.location_quest_locations (
    id integer NOT NULL,
    name text NOT NULL,
    description text DEFAULT ''::text NOT NULL,
    category text DEFAULT 'location'::text NOT NULL,
    map_url text DEFAULT ''::text NOT NULL,
    qr_token text DEFAULT (gen_random_uuid())::text NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    is_final boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    sequence_order integer DEFAULT 0 NOT NULL,
    name_en text,
    description_en text,
    slug text
);


ALTER TABLE public.location_quest_locations OWNER TO woody_bot;

--
-- Name: location_quest_locations_id_seq; Type: SEQUENCE; Schema: public; Owner: woody_bot
--

CREATE SEQUENCE public.location_quest_locations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.location_quest_locations_id_seq OWNER TO woody_bot;

--
-- Name: location_quest_locations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: woody_bot
--

ALTER SEQUENCE public.location_quest_locations_id_seq OWNED BY public.location_quest_locations.id;


--
-- Name: loyalty_config; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.loyalty_config (
    id integer DEFAULT 1 NOT NULL,
    config jsonb DEFAULT '{}'::jsonb NOT NULL,
    progressive_cashback text DEFAULT '[2,3,4,5]'::text,
    happy_hour_enabled boolean DEFAULT false,
    happy_hour_discount integer DEFAULT 10,
    happy_hour_start integer DEFAULT 18,
    happy_hour_end integer DEFAULT 21,
    marketing_badges_hidden boolean DEFAULT false NOT NULL
);


ALTER TABLE public.loyalty_config OWNER TO woody_bot;

--
-- Name: loyalty_idempotency_keys; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.loyalty_idempotency_keys (
    key text NOT NULL,
    tx_id text NOT NULL,
    telegram_id bigint NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.loyalty_idempotency_keys OWNER TO woody_bot;

--
-- Name: loyalty_profiles; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.loyalty_profiles (
    telegram_id bigint NOT NULL,
    total_spent double precision DEFAULT 0,
    bonus_balance double precision DEFAULT 0,
    tier character varying(20) DEFAULT 'none'::character varying,
    referral_code character varying(50),
    referred_by bigint,
    referral_count integer DEFAULT 0,
    first_purchase_at timestamp with time zone,
    manager_telegram_id bigint,
    is_blocked boolean DEFAULT false,
    created_at timestamp with time zone DEFAULT now(),
    age_verified boolean DEFAULT false NOT NULL,
    date_of_birth date
);


ALTER TABLE public.loyalty_profiles OWNER TO woody_bot;

--
-- Name: loyalty_tiers; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.loyalty_tiers (
    tier character varying(20) NOT NULL,
    name character varying(50) NOT NULL,
    min_points integer DEFAULT 0 NOT NULL,
    discount_percent integer DEFAULT 0 NOT NULL,
    points_multiplier real DEFAULT 1.0 NOT NULL,
    perks text[] DEFAULT '{}'::text[] NOT NULL,
    icon character varying(10) DEFAULT ''::character varying NOT NULL,
    color character varying(20) DEFAULT ''::character varying NOT NULL
);


ALTER TABLE public.loyalty_tiers OWNER TO woody_bot;

--
-- Name: manager_commissions; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.manager_commissions (
    id integer NOT NULL,
    manager_id integer NOT NULL,
    order_id text NOT NULL,
    order_total numeric(12,2) NOT NULL,
    commission_rate numeric(5,2) NOT NULL,
    commission_amount numeric(12,2) NOT NULL,
    client_telegram_id bigint NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.manager_commissions OWNER TO woody_bot;

--
-- Name: manager_commissions_id_seq; Type: SEQUENCE; Schema: public; Owner: woody_bot
--

CREATE SEQUENCE public.manager_commissions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.manager_commissions_id_seq OWNER TO woody_bot;

--
-- Name: manager_commissions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: woody_bot
--

ALTER SEQUENCE public.manager_commissions_id_seq OWNED BY public.manager_commissions.id;


--
-- Name: manager_payouts; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.manager_payouts (
    id integer NOT NULL,
    manager_id integer NOT NULL,
    amount numeric(12,2) NOT NULL,
    type text DEFAULT 'cash'::text NOT NULL,
    status text DEFAULT 'pending'::text NOT NULL,
    note text,
    admin_note text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    completed_at timestamp with time zone
);


ALTER TABLE public.manager_payouts OWNER TO woody_bot;

--
-- Name: manager_payouts_id_seq; Type: SEQUENCE; Schema: public; Owner: woody_bot
--

CREATE SEQUENCE public.manager_payouts_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.manager_payouts_id_seq OWNER TO woody_bot;

--
-- Name: manager_payouts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: woody_bot
--

ALTER SEQUENCE public.manager_payouts_id_seq OWNED BY public.manager_payouts.id;


--
-- Name: managers; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.managers (
    telegram_id bigint NOT NULL,
    name text NOT NULL,
    username text,
    ref_code character varying(50),
    created_at timestamp with time zone DEFAULT now(),
    commission_rate double precision DEFAULT 0
);


ALTER TABLE public.managers OWNER TO woody_bot;

--
-- Name: message_history; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.message_history (
    id bigint NOT NULL,
    chat_id bigint NOT NULL,
    user_id bigint NOT NULL,
    role text NOT NULL,
    content text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.message_history OWNER TO woody_bot;

--
-- Name: message_history_id_seq; Type: SEQUENCE; Schema: public; Owner: woody_bot
--

CREATE SEQUENCE public.message_history_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.message_history_id_seq OWNER TO woody_bot;

--
-- Name: message_history_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: woody_bot
--

ALTER SEQUENCE public.message_history_id_seq OWNED BY public.message_history.id;


--
-- Name: notification_queue; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.notification_queue (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    telegram_id bigint NOT NULL,
    kind character varying(50) NOT NULL,
    payload jsonb DEFAULT '{}'::jsonb NOT NULL,
    scheduled_at timestamp with time zone DEFAULT now() NOT NULL,
    processed_at timestamp with time zone,
    attempts integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.notification_queue OWNER TO woody_bot;

--
-- Name: order_fraud_events; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.order_fraud_events (
    id bigint NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    telegram_id bigint,
    code text NOT NULL,
    catalog text,
    item_id text,
    claimed_subtotal double precision,
    expected_subtotal double precision
);


ALTER TABLE public.order_fraud_events OWNER TO woody_bot;

--
-- Name: order_fraud_events_id_seq; Type: SEQUENCE; Schema: public; Owner: woody_bot
--

CREATE SEQUENCE public.order_fraud_events_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.order_fraud_events_id_seq OWNER TO woody_bot;

--
-- Name: order_fraud_events_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: woody_bot
--

ALTER SEQUENCE public.order_fraud_events_id_seq OWNED BY public.order_fraud_events.id;


--
-- Name: order_idempotency_keys; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.order_idempotency_keys (
    key text NOT NULL,
    order_id text NOT NULL,
    telegram_id bigint,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.order_idempotency_keys OWNER TO woody_bot;

--
-- Name: orders; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.orders (
    id character varying(36) NOT NULL,
    telegram_id bigint,
    customer_name text,
    customer_phone text,
    customer_telegram text,
    items jsonb DEFAULT '[]'::jsonb NOT NULL,
    subtotal double precision DEFAULT 0 NOT NULL,
    bonus_used double precision DEFAULT 0 NOT NULL,
    total double precision DEFAULT 0 NOT NULL,
    status character varying(30) DEFAULT 'pending'::character varying,
    shop_id character varying(36),
    created_at timestamp with time zone DEFAULT now(),
    stars_used bigint DEFAULT 0 NOT NULL,
    delivery_address text,
    delivery_notes text,
    age_confirmed boolean DEFAULT false NOT NULL,
    delivery_zone_id text
);


ALTER TABLE public.orders OWNER TO woody_bot;

--
-- Name: pirate_quest_config; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.pirate_quest_config (
    id integer DEFAULT 1 NOT NULL,
    is_enabled boolean DEFAULT false NOT NULL,
    title text DEFAULT ''::text NOT NULL,
    subtitle text DEFAULT ''::text NOT NULL,
    prize_title text DEFAULT ''::text NOT NULL,
    prize_description text DEFAULT ''::text NOT NULL,
    prize_instruction text DEFAULT ''::text NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    cover_image_url text DEFAULT ''::text NOT NULL,
    CONSTRAINT pirate_quest_config_id_check CHECK ((id = 1))
);


ALTER TABLE public.pirate_quest_config OWNER TO woody_bot;

--
-- Name: pirate_quest_prizes; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.pirate_quest_prizes (
    code text NOT NULL,
    telegram_id bigint NOT NULL,
    issued_at timestamp with time zone DEFAULT now() NOT NULL,
    redeemed_at timestamp with time zone,
    redeemed_by bigint
);


ALTER TABLE public.pirate_quest_prizes OWNER TO woody_bot;

--
-- Name: pirate_quest_progress; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.pirate_quest_progress (
    telegram_id bigint NOT NULL,
    stage_id bigint NOT NULL,
    scanned_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.pirate_quest_progress OWNER TO woody_bot;

--
-- Name: pirate_quest_stages; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.pirate_quest_stages (
    id bigint NOT NULL,
    stage_order integer NOT NULL,
    qr_token text NOT NULL,
    name text NOT NULL,
    description text DEFAULT ''::text NOT NULL,
    hint text DEFAULT ''::text NOT NULL,
    success_message text DEFAULT ''::text NOT NULL,
    photo_url text DEFAULT ''::text NOT NULL,
    map_image_url text DEFAULT ''::text NOT NULL,
    lat double precision,
    lon double precision,
    map_url text DEFAULT ''::text NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.pirate_quest_stages OWNER TO woody_bot;

--
-- Name: pirate_quest_stages_id_seq; Type: SEQUENCE; Schema: public; Owner: woody_bot
--

CREATE SEQUENCE public.pirate_quest_stages_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.pirate_quest_stages_id_seq OWNER TO woody_bot;

--
-- Name: pirate_quest_stages_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: woody_bot
--

ALTER SEQUENCE public.pirate_quest_stages_id_seq OWNED BY public.pirate_quest_stages.id;


--
-- Name: places; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.places (
    id character varying(36) DEFAULT gen_random_uuid() NOT NULL,
    name character varying(200) NOT NULL,
    name_en character varying(200),
    description text,
    description_en text,
    lat double precision NOT NULL,
    lon double precision NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.places OWNER TO woody_bot;

--
-- Name: plant_rewards; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.plant_rewards (
    id text NOT NULL,
    plant_id text NOT NULL,
    user_id text NOT NULL,
    strain_id text NOT NULL,
    strain_name text NOT NULL,
    discount_percent integer DEFAULT 10,
    bonus_points integer DEFAULT 100,
    expires_at timestamp without time zone NOT NULL,
    is_used boolean DEFAULT false,
    created_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.plant_rewards OWNER TO woody_bot;

--
-- Name: profile_quest_entries; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.profile_quest_entries (
    telegram_id bigint NOT NULL,
    quest_id bigint NOT NULL,
    entered_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.profile_quest_entries OWNER TO woody_bot;

--
-- Name: profile_quest_progress; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.profile_quest_progress (
    telegram_id bigint NOT NULL,
    quest_id bigint NOT NULL,
    stage_id bigint NOT NULL,
    completed_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.profile_quest_progress OWNER TO woody_bot;

--
-- Name: profile_quest_stages; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.profile_quest_stages (
    id bigint NOT NULL,
    quest_id bigint NOT NULL,
    stage_order integer NOT NULL,
    title text NOT NULL,
    body text DEFAULT ''::text NOT NULL,
    image_url text DEFAULT ''::text NOT NULL,
    code_hash text NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    title_en text DEFAULT ''::text NOT NULL,
    body_en text DEFAULT ''::text NOT NULL
);


ALTER TABLE public.profile_quest_stages OWNER TO woody_bot;

--
-- Name: profile_quest_stages_id_seq; Type: SEQUENCE; Schema: public; Owner: woody_bot
--

CREATE SEQUENCE public.profile_quest_stages_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.profile_quest_stages_id_seq OWNER TO woody_bot;

--
-- Name: profile_quest_stages_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: woody_bot
--

ALTER SEQUENCE public.profile_quest_stages_id_seq OWNED BY public.profile_quest_stages.id;


--
-- Name: profile_quests; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.profile_quests (
    id bigint NOT NULL,
    title text NOT NULL,
    description text DEFAULT ''::text NOT NULL,
    image_url text DEFAULT ''::text NOT NULL,
    is_published boolean DEFAULT false NOT NULL,
    sort_order integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    unlock_code_hash text DEFAULT ''::text NOT NULL,
    title_en text DEFAULT ''::text NOT NULL,
    description_en text DEFAULT ''::text NOT NULL
);


ALTER TABLE public.profile_quests OWNER TO woody_bot;

--
-- Name: profile_quests_id_seq; Type: SEQUENCE; Schema: public; Owner: woody_bot
--

CREATE SEQUENCE public.profile_quests_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.profile_quests_id_seq OWNER TO woody_bot;

--
-- Name: profile_quests_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: woody_bot
--

ALTER SEQUENCE public.profile_quests_id_seq OWNED BY public.profile_quests.id;


--
-- Name: promo_deliveries; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.promo_deliveries (
    dedup_key text NOT NULL,
    telegram_id bigint NOT NULL,
    status text NOT NULL,
    detail text,
    sent_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT promo_deliveries_status CHECK ((status = ANY (ARRAY['sent'::text, 'failed'::text])))
);


ALTER TABLE public.promo_deliveries OWNER TO woody_bot;

--
-- Name: promo_muted; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.promo_muted (
    telegram_id bigint NOT NULL,
    muted_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.promo_muted OWNER TO woody_bot;

--
-- Name: promo_posts; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.promo_posts (
    id character varying(36) DEFAULT gen_random_uuid() NOT NULL,
    dedup_key text NOT NULL,
    kind text NOT NULL,
    subject_id text NOT NULL,
    subject_name text NOT NULL,
    body text NOT NULL,
    source text DEFAULT 'fallback'::text NOT NULL,
    drafted_at timestamp with time zone DEFAULT now() NOT NULL,
    published_at timestamp with time zone,
    published_by bigint,
    link_payload text,
    image_url text,
    CONSTRAINT promo_posts_body_not_empty CHECK ((body <> ''::text)),
    CONSTRAINT promo_posts_kind_not_empty CHECK ((kind <> ''::text))
);


ALTER TABLE public.promo_posts OWNER TO woody_bot;

--
-- Name: quest_bookings; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.quest_bookings (
    id character varying(36) DEFAULT gen_random_uuid() NOT NULL,
    quest_id character varying(36) NOT NULL,
    telegram_id bigint NOT NULL,
    seats integer DEFAULT 1 NOT NULL,
    status character varying(30) DEFAULT 'confirmed'::character varying NOT NULL,
    idempotency_key character varying(120),
    username text,
    first_name text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT quest_bookings_status_check CHECK (((status)::text = ANY ((ARRAY['confirmed'::character varying, 'cancelled'::character varying, 'pending_confirmation'::character varying])::text[])))
);


ALTER TABLE public.quest_bookings OWNER TO woody_bot;

--
-- Name: quest_places; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.quest_places (
    id text NOT NULL,
    name text NOT NULL,
    category text NOT NULL,
    lat double precision NOT NULL,
    lon double precision NOT NULL,
    description text,
    image_url text,
    is_available boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.quest_places OWNER TO woody_bot;

--
-- Name: quests; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.quests (
    id character varying(36) DEFAULT gen_random_uuid() NOT NULL,
    title character varying(200) NOT NULL,
    title_en character varying(200),
    description text NOT NULL,
    description_en text,
    duration_minutes integer DEFAULT 120 NOT NULL,
    difficulty character varying(20) DEFAULT 'easy'::character varying NOT NULL,
    price_baht numeric(10,2),
    image_url text,
    photos jsonb DEFAULT '[]'::jsonb NOT NULL,
    conditions text,
    conditions_en text,
    meeting_point text,
    max_seats integer,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.quests OWNER TO woody_bot;

--
-- Name: referral_events; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.referral_events (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    referrer_id bigint NOT NULL,
    referred_id bigint NOT NULL,
    code character varying(50) NOT NULL,
    bonus_paid double precision DEFAULT 0 NOT NULL,
    status character varying(20) DEFAULT 'pending'::character varying NOT NULL,
    source character varying(50),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    confirmed_at timestamp with time zone
);


ALTER TABLE public.referral_events OWNER TO woody_bot;

--
-- Name: referral_milestones; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.referral_milestones (
    referrer_id bigint NOT NULL,
    milestone integer NOT NULL,
    bonus_amount double precision DEFAULT 0 NOT NULL,
    achieved_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.referral_milestones OWNER TO woody_bot;

--
-- Name: rental_terms; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.rental_terms (
    id character varying(36) NOT NULL,
    band text NOT NULL,
    min_days integer NOT NULL,
    max_days integer,
    discount_min double precision NOT NULL,
    discount_max double precision NOT NULL,
    CONSTRAINT rental_terms_days_ordered CHECK (((max_days IS NULL) OR (max_days >= min_days))),
    CONSTRAINT rental_terms_discount_is_a_fraction CHECK (((discount_min >= (0)::double precision) AND (discount_max < (1)::double precision))),
    CONSTRAINT rental_terms_discount_ordered CHECK ((discount_max >= discount_min)),
    CONSTRAINT rental_terms_min_days_check CHECK ((min_days > 0))
);


ALTER TABLE public.rental_terms OWNER TO woody_bot;

--
-- Name: sets; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.sets (
    id text NOT NULL,
    name text NOT NULL,
    description text,
    icon text,
    strains text[],
    total_price integer,
    discount_percent integer DEFAULT 0,
    target_mood text,
    time_of_day text,
    is_available boolean DEFAULT true,
    image_url text,
    created_at timestamp without time zone DEFAULT now(),
    description_localized jsonb DEFAULT '{}'::jsonb,
    video_url text,
    name_en text,
    description_en text,
    strain_ids text[] DEFAULT '{}'::text[] NOT NULL,
    accessory_ids text[] DEFAULT '{}'::text[] NOT NULL,
    is_deal_of_day boolean DEFAULT false NOT NULL,
    total_weight_grams double precision DEFAULT 0 NOT NULL,
    badge character varying(20) DEFAULT 'none'::character varying NOT NULL,
    garden_eligible boolean DEFAULT true NOT NULL
);


ALTER TABLE public.sets OWNER TO woody_bot;

--
-- Name: share_events; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.share_events (
    id text NOT NULL,
    telegram_id bigint NOT NULL,
    channel character varying(20) NOT NULL,
    content_kind character varying(30) NOT NULL,
    content_id text NOT NULL,
    shared_at timestamp with time zone DEFAULT now() NOT NULL,
    source character varying(30)
);


ALTER TABLE public.share_events OWNER TO woody_bot;

--
-- Name: stars_idempotency_keys; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.stars_idempotency_keys (
    external_tx_id character varying(100) NOT NULL,
    telegram_id bigint NOT NULL,
    amount bigint NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.stars_idempotency_keys OWNER TO woody_bot;

--
-- Name: stars_transactions; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.stars_transactions (
    id character varying(36) NOT NULL,
    telegram_id bigint NOT NULL,
    amount bigint NOT NULL,
    balance_after bigint NOT NULL,
    source character varying(50) NOT NULL,
    reason character varying(100) NOT NULL,
    external_tx_id character varying(100),
    related_order_id character varying(36),
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.stars_transactions OWNER TO woody_bot;

--
-- Name: strain_of_day_log; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.strain_of_day_log (
    id integer NOT NULL,
    action text NOT NULL,
    strain_id text,
    strain_name text,
    discount_percent integer,
    expires_at timestamp with time zone,
    admin_telegram_id bigint NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.strain_of_day_log OWNER TO woody_bot;

--
-- Name: strain_of_day_log_id_seq; Type: SEQUENCE; Schema: public; Owner: woody_bot
--

CREATE SEQUENCE public.strain_of_day_log_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.strain_of_day_log_id_seq OWNER TO woody_bot;

--
-- Name: strain_of_day_log_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: woody_bot
--

ALTER SEQUENCE public.strain_of_day_log_id_seq OWNED BY public.strain_of_day_log.id;


--
-- Name: strain_reviews; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.strain_reviews (
    id character varying(36) NOT NULL,
    telegram_id bigint NOT NULL,
    strain_id character varying(36) NOT NULL,
    order_id character varying(36) NOT NULL,
    rating integer NOT NULL,
    comment text DEFAULT ''::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    approved boolean DEFAULT true NOT NULL,
    CONSTRAINT strain_reviews_rating_check CHECK (((rating >= 1) AND (rating <= 5)))
);


ALTER TABLE public.strain_reviews OWNER TO woody_bot;

--
-- Name: strains; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.strains (
    id character varying(36) DEFAULT (gen_random_uuid())::text NOT NULL,
    name text NOT NULL,
    category character varying(50),
    thc_percent double precision,
    cbd_percent double precision,
    effect text,
    flavor_profile text,
    description text,
    price_per_gram double precision DEFAULT 0 NOT NULL,
    available_grams double precision,
    image_url text,
    is_available boolean DEFAULT true,
    is_strain_of_day boolean DEFAULT false,
    strain_of_day_discount double precision DEFAULT 0,
    strain_of_day_set_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now(),
    video_url text,
    strain_of_day_since timestamp with time zone,
    strain_of_day_until timestamp with time zone,
    is_bestseller boolean DEFAULT false,
    name_en text,
    description_en text,
    effect_en text,
    flavor_profile_en text,
    strain_type_en text,
    discount_percent double precision DEFAULT 0 NOT NULL,
    sale_price double precision,
    discount_active boolean DEFAULT false NOT NULL,
    discount_until timestamp with time zone,
    is_best_seller boolean DEFAULT false NOT NULL,
    is_new_arrival boolean DEFAULT false NOT NULL,
    new_arrival_until timestamp with time zone,
    display_order integer DEFAULT 0 NOT NULL,
    sale_active boolean DEFAULT false NOT NULL,
    sale_until timestamp with time zone,
    new_until timestamp with time zone,
    garden_eligible boolean DEFAULT true NOT NULL
);


ALTER TABLE public.strains OWNER TO woody_bot;

--
-- Name: tea_products; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.tea_products (
    id text NOT NULL,
    name text NOT NULL,
    subcategory text NOT NULL,
    description text,
    price double precision NOT NULL,
    stock integer DEFAULT 0,
    image_url text,
    video_url text,
    is_available boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now(),
    name_en text,
    description_en text,
    subcategory_en text,
    garden_eligible boolean DEFAULT true NOT NULL
);


ALTER TABLE public.tea_products OWNER TO woody_bot;

--
-- Name: tea_sets; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.tea_sets (
    id text NOT NULL,
    name text NOT NULL,
    description text,
    description_localized jsonb DEFAULT '{}'::jsonb,
    icon text,
    items text[],
    total_price double precision,
    discount_percent double precision DEFAULT 0,
    is_available boolean DEFAULT true,
    image_url text,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now(),
    name_en text,
    description_en text,
    video_url text,
    garden_eligible boolean DEFAULT true NOT NULL
);


ALTER TABLE public.tea_sets OWNER TO woody_bot;

--
-- Name: tech_nodes; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.tech_nodes (
    id character varying(50) NOT NULL,
    name character varying(100) NOT NULL,
    description text DEFAULT ''::text NOT NULL,
    category character varying(50) DEFAULT ''::character varying NOT NULL,
    icon character varying(10) DEFAULT ''::character varying NOT NULL,
    status character varying(20) DEFAULT 'locked'::character varying NOT NULL,
    xp_required integer DEFAULT 0 NOT NULL,
    xp_reward integer DEFAULT 0 NOT NULL,
    dependencies text[] DEFAULT '{}'::text[] NOT NULL,
    unlocks text[] DEFAULT '{}'::text[] NOT NULL,
    features text[] DEFAULT '{}'::text[] NOT NULL,
    estimated_hours integer DEFAULT 0 NOT NULL,
    priority integer DEFAULT 3 NOT NULL
);


ALTER TABLE public.tech_nodes OWNER TO woody_bot;

--
-- Name: treasure_hunts; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.treasure_hunts (
    id text NOT NULL,
    name text NOT NULL,
    description text DEFAULT ''::text,
    image_url text DEFAULT ''::text,
    black_mark_title text DEFAULT 'Pirate Party'::text NOT NULL,
    black_mark_description text DEFAULT ''::text,
    black_mark_image_url text DEFAULT ''::text,
    black_mark_event_date timestamp with time zone,
    black_mark_event_location text DEFAULT ''::text,
    is_active boolean DEFAULT false,
    starts_at timestamp with time zone,
    ends_at timestamp with time zone,
    start_lat double precision DEFAULT 9.709095,
    start_lon double precision DEFAULT 99.992578,
    start_name text DEFAULT 'Woody Weed Shop'::text,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.treasure_hunts OWNER TO woody_bot;

--
-- Name: user_achievements; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.user_achievements (
    telegram_id bigint NOT NULL,
    achievement_id character varying(50) NOT NULL,
    unlocked_at timestamp with time zone DEFAULT now() NOT NULL,
    notified boolean DEFAULT false NOT NULL
);


ALTER TABLE public.user_achievements OWNER TO woody_bot;

--
-- Name: user_hunt_progress; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.user_hunt_progress (
    id text NOT NULL,
    telegram_id bigint NOT NULL,
    hunt_id text NOT NULL,
    checkpoint_id text NOT NULL,
    checked_in_at timestamp without time zone DEFAULT now(),
    check_in_lat real,
    check_in_lon real,
    check_in_method text DEFAULT 'qr_gps'::text
);


ALTER TABLE public.user_hunt_progress OWNER TO woody_bot;

--
-- Name: user_languages; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.user_languages (
    telegram_id bigint NOT NULL,
    language character varying(10) DEFAULT 'en'::character varying,
    timezone character varying(50) DEFAULT 'Asia/Bangkok'::character varying,
    first_name text,
    updated_at timestamp with time zone DEFAULT now(),
    last_name text,
    username text
);


ALTER TABLE public.user_languages OWNER TO woody_bot;

--
-- Name: user_plants; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.user_plants (
    id text NOT NULL,
    user_id text NOT NULL,
    strain_id text NOT NULL,
    strain_name text NOT NULL,
    current_stage text DEFAULT 'seed'::text NOT NULL,
    planted_at timestamp without time zone DEFAULT now(),
    is_completed boolean DEFAULT false,
    harvested_at timestamp without time zone,
    reward_claimed boolean DEFAULT false,
    created_at timestamp without time zone DEFAULT now(),
    water_count integer DEFAULT 0,
    last_watered_at timestamp without time zone
);


ALTER TABLE public.user_plants OWNER TO woody_bot;

--
-- Name: user_quest_progress; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.user_quest_progress (
    id integer NOT NULL,
    telegram_id bigint NOT NULL,
    location_id integer NOT NULL,
    scanned_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.user_quest_progress OWNER TO woody_bot;

--
-- Name: user_quest_progress_id_seq; Type: SEQUENCE; Schema: public; Owner: woody_bot
--

CREATE SEQUENCE public.user_quest_progress_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.user_quest_progress_id_seq OWNER TO woody_bot;

--
-- Name: user_quest_progress_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: woody_bot
--

ALTER SEQUENCE public.user_quest_progress_id_seq OWNED BY public.user_quest_progress.id;


--
-- Name: user_settings; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.user_settings (
    telegram_id bigint NOT NULL,
    language text DEFAULT 'ru'::text,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now(),
    first_name text,
    is_blocked boolean DEFAULT false,
    timezone text DEFAULT 'Asia/Bangkok'::text
);


ALTER TABLE public.user_settings OWNER TO woody_bot;

--
-- Name: user_stars; Type: TABLE; Schema: public; Owner: woody_bot
--

CREATE TABLE public.user_stars (
    telegram_id bigint NOT NULL,
    balance bigint DEFAULT 0 NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.user_stars OWNER TO woody_bot;

--
-- Name: admin_audit id; Type: DEFAULT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.admin_audit ALTER COLUMN id SET DEFAULT nextval('public.admin_audit_id_seq'::regclass);


--
-- Name: admin_tasks id; Type: DEFAULT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.admin_tasks ALTER COLUMN id SET DEFAULT nextval('public.admin_tasks_id_seq'::regclass);


--
-- Name: block_history id; Type: DEFAULT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.block_history ALTER COLUMN id SET DEFAULT nextval('public.block_history_id_seq'::regclass);


--
-- Name: engagement_log id; Type: DEFAULT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.engagement_log ALTER COLUMN id SET DEFAULT nextval('public.engagement_log_id_seq'::regclass);


--
-- Name: event_comments id; Type: DEFAULT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.event_comments ALTER COLUMN id SET DEFAULT nextval('public.event_comments_id_seq'::regclass);


--
-- Name: group_fact_posts id; Type: DEFAULT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.group_fact_posts ALTER COLUMN id SET DEFAULT nextval('public.group_fact_posts_id_seq'::regclass);


--
-- Name: location_quest_locations id; Type: DEFAULT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.location_quest_locations ALTER COLUMN id SET DEFAULT nextval('public.location_quest_locations_id_seq'::regclass);


--
-- Name: manager_commissions id; Type: DEFAULT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.manager_commissions ALTER COLUMN id SET DEFAULT nextval('public.manager_commissions_id_seq'::regclass);


--
-- Name: manager_payouts id; Type: DEFAULT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.manager_payouts ALTER COLUMN id SET DEFAULT nextval('public.manager_payouts_id_seq'::regclass);


--
-- Name: message_history id; Type: DEFAULT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.message_history ALTER COLUMN id SET DEFAULT nextval('public.message_history_id_seq'::regclass);


--
-- Name: order_fraud_events id; Type: DEFAULT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.order_fraud_events ALTER COLUMN id SET DEFAULT nextval('public.order_fraud_events_id_seq'::regclass);


--
-- Name: pirate_quest_stages id; Type: DEFAULT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.pirate_quest_stages ALTER COLUMN id SET DEFAULT nextval('public.pirate_quest_stages_id_seq'::regclass);


--
-- Name: profile_quest_stages id; Type: DEFAULT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.profile_quest_stages ALTER COLUMN id SET DEFAULT nextval('public.profile_quest_stages_id_seq'::regclass);


--
-- Name: profile_quests id; Type: DEFAULT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.profile_quests ALTER COLUMN id SET DEFAULT nextval('public.profile_quests_id_seq'::regclass);


--
-- Name: strain_of_day_log id; Type: DEFAULT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.strain_of_day_log ALTER COLUMN id SET DEFAULT nextval('public.strain_of_day_log_id_seq'::regclass);


--
-- Name: user_quest_progress id; Type: DEFAULT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.user_quest_progress ALTER COLUMN id SET DEFAULT nextval('public.user_quest_progress_id_seq'::regclass);


--
-- Data for Name: _schema_migrations; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public._schema_migrations (name, applied_at) FROM stdin;
001_initial.sql	2026-06-22 15:51:01.385659+00
002_catalog.sql	2026-06-22 15:51:01.398725+00
003_quest.sql	2026-06-22 15:51:01.403918+00
004_garden.sql	2026-06-22 15:51:01.409107+00
005_alter_strains_sotd.sql	2026-06-22 15:51:01.415049+00
006_seed_strain_images.sql	2026-06-22 15:51:01.420524+00
007_referral_events.sql	2026-06-22 15:51:01.42633+00
008_strains_full_seed.sql	2026-06-22 15:51:01.431637+00
009_loyalty_tiers_seed.sql	2026-06-22 15:51:01.436816+00
010_tech_tree_seed.sql	2026-06-22 15:51:01.441985+00
011_strains_force_prices.sql	2026-06-22 15:51:01.44705+00
012_strains_fix_numeric_to_float8.sql	2026-06-22 15:51:01.452559+00
013_catalog_full_seed.sql	2026-06-22 15:51:01.45766+00
014_force_prices.sql	2026-06-22 15:51:01.462679+00
015_catalog_fix_numeric_to_float8.sql	2026-06-22 15:51:01.467856+00
016_bilingual_fields.sql	2026-06-22 15:51:01.473238+00
017_restore_old_prices_and_discounts.sql	2026-06-22 15:51:01.478538+00
018_seed_tea_products.sql	2026-06-22 15:51:01.483953+00
019_add_default_images.sql	2026-06-22 15:51:01.489259+00
020_force_double_precision.sql	2026-06-22 15:51:01.494605+00
021_hunt_checkpoints_fields.sql	2026-06-22 15:51:01.499789+00
022_strains_video_url.sql	2026-06-22 15:51:01.505113+00
023_managers_commission_rate.sql	2026-06-22 15:51:01.512329+00
024_catalog_video_url.sql	2026-06-22 15:51:01.517927+00
025_orders_telegram_nullable.sql	2026-06-22 15:51:01.522915+00
026_garden_backfill_from_orders.sql	2026-06-22 15:51:01.52808+00
027_game_high_scores.sql	2026-06-22 15:51:01.533531+00
028_strain_marketing_flags.sql	2026-06-22 15:51:01.538852+00
029_order_idempotency_keys.sql	2026-06-22 15:51:01.544441+00
030_order_fraud_events.sql	2026-06-22 15:51:01.550123+00
031_block_history.sql	2026-06-22 15:51:01.555396+00
032_loyalty_config_marketing_badges_hidden.sql	2026-06-22 15:51:01.560577+00
033_loyalty_idempotency_keys.sql	2026-06-22 15:51:01.565703+00
034_sets_image_url.sql	2026-06-22 15:51:01.570834+00
035_referral_code_telegram_id.sql	2026-06-22 15:51:01.576128+00
036_garden_backfill_non_strain_orders.sql	2026-06-22 15:51:01.581548+00
037_garden_universal_backfill.sql	2026-06-22 15:51:01.586567+00
038_sets_bilingual.sql	2026-06-22 15:51:01.591634+00
039_sets_columns.sql	2026-06-22 15:51:01.597247+00
040_sets_packs_fields.sql	2026-06-22 15:51:01.602602+00
041_garden_choose_product.sql	2026-06-22 15:51:01.609989+00
042_stars_currency.sql	2026-07-14 08:57:46.063378+00
043_events_booking.sql	2026-07-24 12:05:05.656955+00
044_order_delivery_fields.sql	2026-07-24 13:39:43.531745+00
045_events_waitlist_status.sql	2026-07-24 13:39:43.559093+00
046_opaque_referral_codes.sql	2026-07-25 06:41:40.241193+00
047_age_verification.sql	2026-07-25 06:41:40.251539+00
048_client_error_logs.sql	2026-07-25 06:41:40.259283+00
049_strain_reviews.sql	2026-07-25 06:41:40.271893+00
050_lab_certificates.sql	2026-07-25 06:41:40.283346+00
051_events_stars_price.sql	2026-07-25 06:41:40.287991+00
052_event_reminders.sql	2026-07-25 06:41:40.292815+00
053_fix_variant_c_uuid_ids.sql	2026-07-25 06:41:40.299954+00
054_fix_lab_cert_numeric_to_double.sql	2026-07-25 06:41:40.308208+00
055_event_photos_video.sql	2026-08-05 07:52:51.856654+00
056_garden_plants_updated_at.sql	2026-08-05 12:18:17.298503+00
057_order_checkout_compliance.sql	2026-08-07 11:01:56.499048+00
058_garden_plants_reminder_sent_at.sql	2026-08-07 15:48:41.694404+00
059_cart_tables.sql	2026-08-07 16:36:34.378343+00
060_delivery_zones.sql	2026-08-07 16:36:34.423109+00
061_cart_abandonment.sql	2026-08-07 17:26:47.153491+00
062_cart_recovery_variant.sql	2026-08-07 17:55:33.746888+00
063_client_event_logs.sql	2026-08-07 17:55:33.768096+00
064_bonus_tx_related_order_index.sql	2026-08-07 18:30:11.105641+00
065_garden_streaks.sql	2026-08-07 20:35:37.65299+00
066_garden_social.sql	2026-08-07 21:22:18.60163+00
067_notification_queue.sql	2026-08-07 23:10:45.950105+00
068_referral_milestones.sql	2026-08-07 23:10:45.975711+00
069_share_events_source.sql	2026-08-07 23:42:29.313718+00
069_fix_streak_last_watered_at_type.sql	2026-08-09 11:45:43.894505+00
070_event_bookings_username.sql	2026-08-10 06:43:58.656584+00
071_delivery_zones_koh_phangan.sql	2026-08-10 12:24:38.955899+00
072_fix_garden_reminder_timestamp_types.sql	2026-08-11 21:05:41.625502+00
073_user_identity.sql	2026-08-18 08:18:44.373542+00
074_promo_posts.sql	2026-08-19 15:18:53.049586+00
075_promo_muted.sql	2026-08-19 16:10:20.857046+00
076_promo_broadcast.sql	2026-08-22 10:22:27.23478+00
077_bikes.sql	2026-09-13 11:49:11.991375+00
078_bike_units.sql	2026-09-13 11:49:12.018846+00
079_rental_terms.sql	2026-09-13 11:49:12.038995+00
080_bike_service_records.sql	2026-09-13 11:49:12.05766+00
081_cart_rental_lines.sql	2026-09-13 11:49:12.089582+00
082_bikes_seed.sql	2026-09-13 11:49:12.109024+00
083_drop_cannabis_catalog.sql	2026-09-13 11:49:12.151757+00
077_quest_progress_and_order.sql	2026-09-20 14:22:32.591084+00
078_pirate_quest.sql	2026-09-21 09:10:18.596719+00
079_pirate_quest_cover.sql	2026-09-22 09:52:10.060019+00
080_profile_quests.sql	2026-09-23 13:32:32.618854+00
081_quest_entry_and_i18n.sql	2026-09-24 03:09:57.751334+00
082_good_time_agency.sql	2026-11-26 06:11:39.757921+00
083_admin_audit.sql	2026-11-27 12:20:29.242167+00
083_event_hebrew.sql	2026-12-16 17:45:23.522975+00
\.


--
-- Data for Name: _sqlx_migrations; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public._sqlx_migrations (version, description, installed_on, success, checksum, execution_time) FROM stdin;
1	initial	2026-04-28 13:23:09.829568+00	t	\\xa332131fbbf4ddd08cd9f541d256b8bba6635c2ee9b8cb7de0dbbb9b87f36e8acb4bb1d204eb1a84a8ba7c6b2b59dd20	340641083
\.


--
-- Data for Name: accessories; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.accessories (id, name, category, description, price, stock, image_url, is_available, created_at, updated_at, video_url, name_en, description_en, category_en, garden_eligible) FROM stdin;
1d2336ac-368c-4282-9139-add488b04231	Asia 420 United	papers	Asia 420 United\n\nSlim rolling papers designed for a smooth and even burn. Made from thin, lightweight paper with natural gum for easy rolling and a secure seal. Simple, clean taste with reliable everyday performance.	200	15	/assets/uploads/d2697125.webp	f	2026-06-20 10:57:49.632957	2026-06-20 10:57:49.632957	\N	\N	Asia 420 United\n\nSlim rolling papers designed for a smooth and even burn. Made from thin, lightweight paper with natural gum for easy rolling and a secure seal. Simple, clean taste with reliable everyday performance.	\N	t
0dc142e6-a0be-479c-8b78-4f894738882e	Elements Papers	papers	Elements Rolling Papers\n\nUltra-thin rice rolling papers designed for a clean, slow, and even burn. Made with natural sugar gum for easy rolling and a secure seal. Lightweight, smooth, and crafted for a premium smoking experience.	100	37	/assets/uploads/48607c11.webp	f	2026-06-20 10:30:24.737575	2026-06-20 10:30:24.737575	\N	\N	Elements Rolling Papers\n\nUltra-thin rice rolling papers designed for a clean, slow, and even burn. Made with natural sugar gum for easy rolling and a secure seal. Lightweight, smooth, and crafted for a premium smoking experience.	\N	t
eeff3184-b0c1-4992-b3d9-8c43924fe53c	Grinder	grinder	Metal Grinder	350	6	/assets/uploads/73eb148e.webp	f	2026-06-17 09:51:00.22223	2026-06-17 09:51:00.22223	\N	\N	Metal Grinder\nDurable metal grinder with unique designs. Compact and reliable. ✨	\N	t
f749568b-58bc-4d1c-bffe-dd8ae1bf6dbe	Grinder Ceramic 3.0	grinder	Керамический гриндер 	2000	1	/assets/uploads/6867f56c.webp	f	2026-07-10 08:56:41.632739	2026-07-10 08:56:41.632739	\N	Grinder Ceramic 3.0	Ceramic grinder	\N	t
fa297ae5-3e2c-406f-a0e1-eeb67d2e56c5	Grinder Ceramic Ultra	grinder	Керамический гриндер	2000	3	/assets/uploads/5a5f0eba.webp	f	2026-07-10 09:00:14.552785	2026-07-10 09:00:14.552785	\N	Grinder Ceramic Ultra	\N	\N	t
8810a35a-ffec-4981-91d4-606f7978dced	Grinder classic	grinder	Plastic Grinder\n\nSimple, lightweight, and reliable. Available in assorted colors. ✨	150	16	/assets/uploads/ea455c76.webp	f	2026-06-17 10:29:10.108036	2026-06-17 10:29:10.108036	\N	\N	Simple, lightweight, and reliable. Available in assorted colors. ✨	\N	t
66bbcbcc-dacb-493b-af91-85ec564bea44	Grinder metal	grinder	Premium Metal Grinder\nHigh-quality metal grinder featuring unique artwork, smooth grinding, and a strong magnetic closure.	450	18	/assets/uploads/6c8e9248.webp	f	2026-06-17 09:41:21.977854	2026-06-17 09:41:21.977854	\N	\N	\N	\N	t
08ecdcd4-d945-4ef8-bb48-c8cd4b52408a	Grinder STORZ & BICKEL	grinder	STORZ & BICKEL Grinder\n\nDurable orange plastic grinder from STORZ & BICKEL. Lightweight, easy to use, and designed for a consistent, efficient grind. Perfect for everyday use. 🔥🍃	600	4	/assets/uploads/4b14a780.webp	f	2026-06-17 10:21:40.895194	2026-06-17 10:21:40.895194	\N	\N	\N	\N	t
f125ad0a-8a23-4606-a592-852cfa38a82f	Grinder Rasta Skull	grinder	Rasta Skull Grinder\n\n50mm metal grinder with a bold Rasta skull design. Durable, compact, and easy to use. 🔥	450	1	/assets/uploads/7d13b6ef.webp	f	2026-06-17 10:16:06.405756	2026-06-17 10:16:06.405756	\N	\N	\N	\N	t
4e6fcb49-0090-4386-9def-3a4e6d3ece32	Grinder Pink Heart	grinder	Pink Heart Grinder\nPremium metal grinder with a cute heart design, sharp teeth, and a strong magnetic lid. Compact, durable, and stylish. 💕🔥🍃	350	3	/assets/uploads/225706cd.webp	f	2026-06-17 09:48:34.243011	2026-06-17 09:48:34.243011	\N	\N	\N	\N	t
52ca4f35-19f2-4489-811c-cf571bd5c1d2	Hornet	papers	Hornet Rolling Papers\n\nSlim, ultra-thin rolling papers designed for a smooth and even burn. Made with lightweight natural paper and natural gum for easy rolling and a secure seal. Clean taste and reliable everyday performance.	100	26	/assets/uploads/bea7073e.webp	f	2026-06-20 11:05:54.894249	2026-06-20 11:05:54.894249	\N	\N	Hornet Rolling Papers\n\nSlim, ultra-thin rolling papers designed for a smooth and even burn. Made with lightweight natural paper and natural gum for easy rolling and a secure seal. Clean taste and reliable everyday performance.	\N	t
e2c25eb8-8e6d-44a5-b011-1e46b4438158	Lux Welcome Rolling Papers Set	papers	Lux Welcome Rolling Papers Set\n\nA premium selection of rolling papers designed for a smooth, slow, and even burn. Made from lightweight paper with natural gum for easy rolling and a secure seal. Perfect for everyday use and exploring different paper styles in one convenient set.	200	5	/assets/uploads/95220acc.webp	f	2026-06-20 11:18:17.506217	2026-06-20 11:18:17.506217	\N	\N	Lux Welcome Rolling Papers Set\n\nA premium selection of rolling papers designed for a smooth, slow, and even burn. Made from lightweight paper with natural gum for easy rolling and a secure seal. Perfect for everyday use and exploring different paper styles in one convenient set.	\N	t
f1a8a580-bea1-4536-84fd-cc1df064996f	Hornet Lemon Rolling Papers	papers	Hornet Lemon Rolling Papers\n\nUltra-thin flavored rolling papers with a refreshing lemon aroma. Designed for a smooth, even burn and easy rolling. Made with natural gum for a secure seal and a pleasant smoking experience.	100	17	/assets/uploads/aa1e9d16.webp	f	2026-06-20 11:11:18.61045	2026-06-20 11:11:18.61045	\N	\N	Hornet Lemon Rolling Papers\n\nUltra-thin flavored rolling papers with a refreshing lemon aroma. Designed for a smooth, even burn and easy rolling. Made with natural gum for a secure seal and a pleasant smoking experience.	\N	t
1bebd48e-2a9b-476c-a54c-80c8481d7b6d	OHIS Pink Rolling Papers	papers	OHIS Pink Rolling Papers\n\nPremium ultra-thin pink rolling papers with a slow, even burn. Made with natural gum adhesive for easy rolling and a secure seal. Stylish design and smooth performance for everyday use.	150	12	/assets/uploads/4caa6954.webp	f	2026-06-20 10:22:27.639514	2026-06-20 10:22:27.639514	\N	\N	OHIS Pink Rolling Papers\n\nPremium ultra-thin pink rolling papers with a slow, even burn. Made with natural gum adhesive for easy rolling and a secure seal. Stylish design and smooth performance for everyday use.	\N	t
372fd6bb-7adc-4b0e-a3a1-8ffd5d5c4010	Slim Jim	papers	Slim Jim Rolling Papers\n\nUltra-thin rolling papers designed for a smooth, slow, and even burn. Made with lightweight paper and natural gum for easy rolling and a secure seal. Clean taste with consistent performance for everyday use.	320	8	/assets/uploads/fae638a7.webp	f	2026-06-20 11:02:43.543821	2026-06-20 11:02:43.543821	\N	\N	Slim Jim Rolling Papers\n\nUltra-thin rolling papers designed for a smooth, slow, and even burn. Made with lightweight paper and natural gum for easy rolling and a secure seal. Clean taste with consistent performance for everyday use.	\N	t
53e7e78c-2531-4bcb-a27a-9f0c929f100d	Cliper Lighter	lighter	Легендарная зажигалка Cliper	50	50	/assets/uploads/467dea33.webp	f	2026-07-12 15:09:56.338208	2026-07-12 15:09:56.338208	\N	Cliper Lighter	Легендарная зажигалка Cliper	\N	t
6ddcb07a-2b67-4294-87e7-5904dd67890c	Field trip rolling papers	papers	Field Trip Rolling Papers – ultra-thin rolling papers made from natural fibers. Slow-burning, smooth, and easy to roll. Perfect for a clean, even smoke. High-quality papers for a premium rolling experience.	400	21	/assets/uploads/6c11667b.webp	f	2026-07-07 10:31:40.085031	2026-07-07 10:31:40.085031	\N	\N	\N	\N	t
598cfbec-4b27-4ce3-a061-dd69c8d15881	Grinder	grinder	Mini Grinder\n\nCompact and durable grinder with a simple design. Lightweight, portable, and easy to use. 🔥🍃	100	2	/assets/uploads/05be6a0d.webp	f	2026-06-17 09:55:58.097022	2026-06-17 09:55:58.097022	\N	\N	\N	\N	t
b8f5af53-7ef5-4c86-89a8-a2c0a888fca4	Grinder Bitcoin	grinder	Bitcoin Grinder\nDurable metal grinder with a Bitcoin-inspired design, sharp teeth, and a strong magnetic lid. Compact and reliable. ₿🔥🍃	400	3	/assets/uploads/6b2d4a8c.webp	f	2026-06-17 09:45:47.508952	2026-06-17 09:45:47.508952	\N	\N	\N	\N	t
744e52a3-878d-4b8a-9cf2-1d41b6dee2ef	Luxx elevate your  experience	papers	Luxx Elevate Your Experience Rolling Papers Set\n\nPremium rolling papers set designed for a smooth, slow, and even burn. Made from ultra-thin lightweight paper with natural gum for easy rolling and a secure seal. Created to enhance comfort, consistency, and overall smoking experience.	200	23	/assets/uploads/cf54ad15.webp	f	2026-06-20 12:47:57.634078	2026-06-20 12:47:57.634078	\N	\N	Luxx Elevate Your Experience Rolling Papers Set\n\nPremium rolling papers set designed for a smooth, slow, and even burn. Made from ultra-thin lightweight paper with natural gum for easy rolling and a secure seal. Created to enhance comfort, consistency, and overall smoking experience.	\N	t
a5898957-0593-4e33-bf44-07250a0cba12	Revolver Mini Metal Grinder	grinder	Mini Metal Grinder\n\nCompact metal grinder with a simple, durable design. Sharp teeth, smooth grinding, and easy portability. 🔥🍃	350	1	/assets/uploads/d8ee94c3.webp	f	2026-06-17 09:53:28.848057	2026-06-17 09:53:28.848057	\N	\N	Compact metal grinder with a simple, durable design. Sharp teeth, smooth grinding, and easy portability. 🔥🍃	\N	t
fafc9e57-d21d-4695-b36d-28364cc9c7c9	Raw classic	papers	RAW Classic Rolling Papers\n\nUnrefined, natural rolling papers made from pure plant fibers for a clean, additive-free experience. Ultra-thin design ensures a slow, even burn with minimal paper taste. Finished with natural tree sap gum for a secure seal and easy rolling.	100	27	/assets/uploads/e82e16db.webp	f	2026-06-20 12:56:21.95026	2026-06-20 12:56:21.95026	\N	\N	RAW Classic Rolling Papers\n\nUnrefined, natural rolling papers made from pure plant fibers for a clean, additive-free experience. Ultra-thin design ensures a slow, even burn with minimal paper taste. Finished with natural tree sap gum for a secure seal and easy rolling.	\N	t
c164d64e-f659-4662-a48d-1094c0c6900c	Trip in Thai	papers	Trip M12 Man Rolling Papers\n\nPremium slim rolling papers designed for a smooth, slow, and even burn. Made from lightweight paper with natural gum for easy rolling and a secure seal. Clean taste and reliable performance for everyday use.	200	13	/assets/uploads/c9faa9c1.webp	f	2026-06-20 11:15:52.849954	2026-06-20 11:15:52.849954	\N	\N	Trip M12 Man Rolling Papers\n\nPremium slim rolling papers designed for a smooth, slow, and even burn. Made from lightweight paper with natural gum for easy rolling and a secure seal. Clean taste and reliable performance for everyday use.	\N	t
6de2a78c-c201-4cc2-bb3e-bcd1f90d911b	Tobacco American spirit 	other	30g -1000\n2g-100	100	30	/assets/uploads/28172d78.webp	f	2026-06-24 08:25:05.200581	2026-06-24 08:25:05.200581	\N	Tobacco American spirit 	30g -1000\n2g-100	Tobacco 	t
ce780140-81de-4975-8aad-19f625afed2f	Бонг «Gili Glass”	bong		4000	1	/assets/uploads/8d22cd82.webp	f	2026-07-10 09:41:08.462095	2026-07-10 09:41:08.462095	\N	Bong “Gili Glass”	\N	\N	t
65482eeb-dd44-44c4-a262-4e5469d5488a	Бонг «Gili Glass” 2.0	bong		3500	1	/assets/uploads/58f5b22d.webp	f	2026-07-10 09:43:58.203657	2026-07-10 09:43:58.203657	\N	Bong “Gili Glass” 2.0	\N	\N	t
c87bb883-e7f6-402e-973f-dc3774172e50	Бонг “Molino”	bong		1000	1	/assets/uploads/c0587345.webp	f	2026-07-10 09:33:29.268518	2026-07-10 09:33:29.268518	\N	Bong “Molino”	\N	\N	t
33d9a2cf-5b57-440a-af98-42699da3d492	Бонг «Алюмминиум»	bong	Стильный алюминиевый Бонг 	3500	3	/assets/uploads/c5b2f930.webp	f	2026-07-10 09:38:44.733477	2026-07-10 09:38:44.733477	\N	Bong “Aluminium”	\N	\N	t
83e7b263-4e09-4927-ba19-d10f1eeb75e1	Бонг «Феникс мал.»	bong		1000	2	/assets/uploads/8b57d582.webp	f	2026-07-10 09:25:19.76895	2026-07-10 09:25:19.76895	\N	Bong “Phoenix”	\N	\N	t
0c9fb223-1f37-407f-bbcf-3102f78df7e8	Трубка для курения «Череп»	pipe	Трубка для курения металическая\nСтиль Череп	450	2	/assets/uploads/0805bc94.webp	f	2026-07-10 09:07:49.320056	2026-07-10 09:07:49.320056	\N	Pipe Skull 	\N	\N	t
f31dbe61-7ef7-4485-b53e-a4cff6a00f93	Трубка Космонавт 	pipe		500	1	/assets/uploads/d543acf3.webp	f	2026-07-10 09:12:51.366574	2026-07-10 09:12:51.366574	\N	Pipe Cosmonaut 	\N	\N	t
b02e5372-fda8-4344-96eb-396014f8918a	Трубка Саксофон 	pipe	Трубка с сеточками в комплекте	500	2	/assets/uploads/55509e28.webp	f	2026-07-10 09:05:06.911273	2026-07-10 09:05:06.911273	\N	Pipe Saxophone 	\N	\N	t
34406638-a884-437d-ab39-06c9b7e1aaea	Трубка «Сетка»	pipe		500	2	/assets/uploads/bc9701e3.webp	f	2026-07-10 09:15:47.548	2026-07-10 09:15:47.548	\N	Pipe “Web”	\N	\N	t
b2fc024a-ca3e-47a2-a65f-61d83e2dfa73	Трубка «Феникс»	pipe		2000	1	/assets/uploads/fdb6ff57.webp	f	2026-07-10 09:19:56.504126	2026-07-10 09:19:56.504126	\N	Pipe “Phoenix”	\N	\N	t
3d3edef2-5c71-474d-bd83-3fc6c3b56c6b	Asia 420 United	papers	Asia 420 United\n\nSlim rolling papers designed for a smooth and even burn. Made from thin, lightweight paper with natural gum for easy rolling and a secure seal. Simple, clean taste with reliable everyday performance.	200	10	/assets/uploads/47c21639.webp	f	2026-06-20 11:00:31.864879	2026-06-20 11:00:31.864879	\N	\N	Asia 420 United\n\nSlim rolling papers designed for a smooth and even burn. Made from thin, lightweight paper with natural gum for easy rolling and a secure seal. Simple, clean taste with reliable everyday performance.	\N	t
7e79571b-d2e4-4485-bd40-154cff4856d1	Bong for Smoke	bong		700	4	/assets/uploads/ae1401b6.webp	f	2026-07-12 15:47:15.286269	2026-07-12 15:47:15.286269	\N	Bong for Smoke	Bong for Smoke	\N	t
dd21b264-cde1-42bf-89ed-c45921dffad9	Bong "WaterGuy"	bong	MiniBong for you adventure 	500	2	/assets/uploads/86147180.webp	f	2026-07-12 15:45:58.89798	2026-07-12 15:45:58.89798	\N	Bong "WaterGuy"	MiniBong for you adventure 	\N	t
2eab7ace-2eba-411e-af91-c834ba2c4e7d	Box for Joints + Case for Lighter	storage	Кейс для косяков/сигарет.	600	3	/assets/uploads/43d3e8b9.webp	f	2026-07-12 15:33:03.360871	2026-07-12 15:33:03.360871	\N	Box for Joints + Case for Lighter	\N	\N	t
06cde987-1295-4d0d-9f76-7884147cdf92	Cap Brown	other	Brown Cap	150	2	/assets/uploads/10df8cbb.webp	f	2026-07-12 15:44:30.368141	2026-07-12 15:44:30.368141	\N	Cap Brown	\N	\N	t
9cdd1fe4-4103-4547-a7ee-8fae2c1b6f43	Cap "Ghost King"	other	Cap "Ghost King"	300	4	/assets/uploads/26c52b91.webp	f	2026-07-12 15:43:35.258734	2026-07-12 15:43:35.258734	\N	Cap "Ghost King"	Cap "Ghost King"	\N	t
35158ea0-8dba-43ed-b2f6-728328f5bb2e	Filter Tip (6)	other		150	15	/assets/uploads/536efd1d.webp	f	2026-07-12 15:53:18.667291	2026-07-12 15:53:18.667291	\N	Filter Tip (6)	Filter Tip (6)	\N	t
bf129544-90ae-4ae1-acfd-0ba4d6581352	Hemp Blunt Cones	other	Hemp Blunt Cones	50	50	/assets/uploads/5eddbe8c.webp	f	2026-07-12 15:11:38.536434	2026-07-12 15:11:38.536434	\N	Hemp Blunt Cones	Hemp Blunt Cones	\N	t
638813f9-f722-4485-9236-d5f5bcbd77d9	PsyDuck Bong	bong	PsyDuck Bong	800	1	/assets/uploads/6e90c455.webp	f	2026-07-12 15:46:31.648372	2026-07-12 15:46:31.648372	\N	PsyDuck Bong	PsyDuck Bong	\N	t
9c2f8c60-56ac-4932-9ada-b5f7030a296f	Woody Case for 5 Joints	storage	Компактный и удобный кейс для хранения и транспортировки до 5 джоинтов. Надёжно защищает оборудование от повреждений и помогает держать всё аккуратно и организованно.	1300	2	/assets/uploads/875ff0b6.webp	f	2026-08-11 14:25:30.786247	2026-08-11 14:25:30.786247	\N	Woody Case for 5 Joints	Compact and convenient case designed to store and transport up to 5 Joints. Provides reliable protection from damage and keeps your equipment organized.	\N	t
fd337a29-0b5d-4f70-9e15-6e144a449386	Virginia Tobacco Manitou "2g"	other		100	150	/assets/uploads/a399313b.webp	f	2026-07-12 15:50:18.93396	2026-07-12 15:50:18.93396	\N	Virginia Tobacco Manitou "2g"	\N	\N	t
70ab38e8-102e-4d4b-af44-023b7a5a6a26	Turbo Lighter	lighter	Turbo-Lighter	100	50	/assets/uploads/5edb5ffb.webp	f	2026-07-12 15:10:39.728649	2026-07-12 15:10:39.728649	\N	Turbo Lighter	Turbo-Lighter	\N	t
aac07c1f-209e-4255-8b1c-93fb3d49df18	Tobacco Captain Black "2g"	other		100	150	/assets/uploads/4b056125.webp	f	2026-07-12 15:51:08.549007	2026-07-12 15:51:08.549007	\N	Tobacco Captain Black "2g"	Tobacco Captain Black "2g"	\N	t
c7a4de92-19cf-40ae-b2e2-0dba47535daa	Кейс на 3 косяка	storage		500	3	/assets/uploads/97df029b.webp	f	2026-07-12 15:34:18.646418	2026-07-12 15:34:18.646418	\N	Case for Joints (3)	\N	\N	t
3605a6ca-95b0-499c-9a17-050846aa1aa7	Колпак "Tits" Двойной 	other	Колпак для двойного покура	250	1	/assets/uploads/44b7c811.webp	f	2026-07-12 15:42:48.933555	2026-07-12 15:42:48.933555	\N	Cap "Tits" Double 	\N	\N	t
80b55deb-d485-49b6-affb-48d153e32005	Стеклянный колпак	other	Обыкновенный стеклянный колпак	100	5	/assets/uploads/94cf586d.webp	f	2026-07-12 15:38:17.776666	2026-07-12 15:38:17.776666	\N	Glass Cap	Just glass cap for bong 	\N	t
23940856-a474-4ef5-b647-49ed25716a99	Упаковка для хранения «SQUID GUARD & MASK»	storage	Стильный набор для фанатов культовых вселенных. В основе — яркий холографический стикер с охранником из «Игры в кальмара», который отлично дополнит любую поверхность. В комплекте идёт тематический брелок-персонаж с логотипом «MASK» — идеально для ключей или рюкзака. Компактно, ярко, с узнаваемым характером.	1500	1	/assets/uploads/1968c0cc.webp	f	2026-08-11 14:42:29.64776	2026-08-11 14:42:29.64776	\N	«SQUID GUARD & MASK» Storage Set	A stylish accessory set for fans of iconic universes. At its core is a vibrant holographic sticker featuring a Guard from "Squid Game," perfect for decorating any surface. The set comes with a themed character keychain featuring the "MASK" logo — ideal for keys or backpacks. Compact, colorful, and full of character.	\N	t
be968d27-8ab1-4372-ab99-8095a8522cc2	Упаковка для хранения "WALTER WHITE"	storage	Упаковка для хранения "WALTER WHITE"\n\nСтильный кейс для мелочей или травки с принтом, вдохновлённым культовым персонажем. Внутри — надёжный зиплок-пакет для герметичного хранения. В комплекте идёт тематический брелок. Компактно, удобно, с характером.	1500	1	/assets/uploads/e1f55c8f.webp	f	2026-08-11 14:32:18.494539	2026-08-11 14:32:18.494539	\N	"WALTER WHITE" Storage Set	"WALTER WHITE" Storage Case\n\nA stylish carry case for small items or herbs, featuring a print inspired by the iconic character. Comes with a reliable zip-lock bag inside for airtight storage. Includes a matching themed keychain. Compact, convenient, and full of character.	\N	t
719d087e-cbfe-4a6e-b7a2-16cb4c666b42	Bong "Baby Yoda"	bong	Компактный бонг \nМалыш Йода	800	1	/assets/uploads/f70e3df2.webp	f	2026-07-12 15:12:56.380791	2026-07-12 15:12:56.380791	\N	Bong "Baby Yoda"	Bong "Baby Yoda"	\N	t
3079ebef-afd3-48cf-8c3a-10b76458b66b	Super bong	bong	Professional metal bong 420	3500	2	/assets/uploads/6ad2c3ae.webp	f	2026-06-17 14:23:12.157703	2026-06-17 14:23:12.157703	\N	Super bong	Professional metal bong 420	Bong	t
b66857b8-13fb-4fe3-826a-7785e3fc3d51	Кейс «BLUNT BABE» для джоинтов и зажигалки	storage	Стильный матовый кейс для хранения скруток и зажигалки. Внутри — надежное отделение, чтобы ничего не помялось. Компактный, удобный, с характерной фиолетовой наклейкой. Твой идеальный компаньон для ежедневного ритуала.	600	1	/assets/uploads/05df581a.webp	f	2026-08-11 14:49:57.772512	2026-08-11 14:49:57.772512	\N	«BLUNT BABE» Joint & Lighter Case	A sleek matte case for storing your pre-rolls and lighter. Inside — a secure compartment to keep everything intact. Compact, convenient, with a signature purple sticker. Your perfect everyday companion for the ritual.	\N	t
1c195d37-f225-40bb-95d2-67e780405602	Упаковка для хранения «2PAC & MASK»	storage	Стильный герметичный пакет для хранения мелочей или травки с принтом, вдохновлённым легендарным 2PAC. Внутри — надёжный зиплок-замок для сохранения свежести и запаха. В комплекте идёт тематический брелок-персонаж из «Маски» на прочном темляке. Компактно, атмосферно, с характером.	1500	1	/assets/uploads/a0dc3a6a.webp	f	2026-08-11 14:45:20.140187	2026-08-11 14:45:20.140187	\N	«TUPAC & MASK» Ziplock Storage Case	A stylish, airtight ziplock bag for storing small items or herbs, featuring a print inspired by the legendary Tupac. Inside — a sturdy ziplock seal to keep things fresh and odor-free. The set comes with a themed character keychain from "Mask" on a durable strap. Compact, atmospheric, and full of character.	\N	t
f707b0d1-9ecc-44a6-aedf-5782ec18c8cc	Упаковка для хранения «MILK & COOKIES»	storage	Игровой и дерзкий дизайн для хранения мелочей или травки. Внутри — зиплок-пакет для герметичного закрытия. В комплекте — стильный брелок. Подходит для тех, кто ценит юмор, удобство и нестандартный подход.	1500	1	/assets/uploads/4316664d.webp	f	2026-08-11 14:36:53.031235	2026-08-11 14:36:53.031235	\N	"MILK & COOKIES" Storage Case	A playful and bold design case for storing small items or herbs. Features a zip-lock bag inside for an airtight seal. Comes with a stylish keychain. Perfect for those who appreciate humor, convenience, and a unique vibe.	\N	t
f27aefb5-7c5e-411e-afab-66b5812cc659	Упаковка для хранения «POPEYE & MASK»	storage	Стильный герметичный пакет для хранения мелочей или травки с принтом, вдохновлённым культовым моряком и его фирменным угощением. Внутри — надёжный зиплок-замок для сохранения свежести и аромата. В комплекте идёт тематический брелок-персонаж из «Маски» на прочном темляке. Компактно, ярко, с морским характером.	1500	1	/assets/uploads/0fdad34e.webp	f	2026-08-11 14:46:56.371359	2026-08-11 14:46:56.371359	\N	«POPEYE & MASK» Ziplock Storage Case	A stylish, airtight ziplock bag for storing small items or herbs, featuring a print inspired by the iconic sailor and his signature treat. Inside — a sturdy ziplock seal to keep things fresh and odor-free. The set comes with a themed character keychain from "Mask" on a durable strap. Compact, vibrant, and full of sailor spirit.	\N	t
65b4a862-d328-4caf-8955-d994661dc3ad	Трубка Joker	pipe		500	1	/assets/uploads/fbf102b8.webp	f	2026-07-10 09:10:34.207561	2026-07-10 09:10:34.207561	\N	Pipe Joker	\N	\N	t
600f1b84-5132-4477-85f9-80c605d97f99	Bong Cap "Phoenix"	other	Качественные колпаки из стекла. \nАмериканский бренд Phoenix  не оставит ваш покур равнодушным	700	2	/assets/uploads/2864f5c3.webp	f	2026-07-12 15:40:58.048801	2026-07-12 15:40:58.048801	\N	Bong Cap "Phoenix"	Качественные колпаки из стекла. \nАмериканский бренд Phoenix  не оставит ваш покур равнодушным	\N	t
add85c88-b99a-4286-ab36-35b01ba21874	Ceramic Square Grinder	grinder	Керамический Гриндер	2000	2	/assets/uploads/acd4b156.webp	f	2026-07-10 08:51:32.955161	2026-07-10 08:51:32.955161	\N	Ceramic Square Grinder	Ceramic grinder	\N	t
f73a50d6-a61c-46b7-8ac2-995a90fe9a45	Grinder Durasell	grinder	Русский\n\nГриндер Durasell Battery — компактный металлический гриндер в оригинальном дизайне батарейки. Острые зубья обеспечивают быстрое и равномерное измельчение, а магнитная крышка надежно фиксируется во время использования. Прочный, удобный и стильный аксессуар для ежедневного использования.	400	1	/assets/uploads/70be1a3f.webp	f	2026-06-19 08:30:33.567214	2026-06-19 08:30:33.567214	\N	\N	English\nDurasell Battery Grinder — a compact metal grinder with a unique battery-inspired design. Sharp teeth provide fast and even grinding, while the magnetic lid ensures a secure fit during use. Durable, convenient, and stylish for everyday use.	\N	t
de097371-398b-44ef-8bf0-53baab2fd985	Hornet	papers	Hornet Rolling Papers\n\nSlim, ultra-thin rolling papers designed for a smooth and even burn. Made with lightweight natural paper and natural gum for easy rolling and a secure seal. Clean taste and reliable everyday performance.	100	16	/assets/uploads/5ea11554.webp	f	2026-06-20 11:08:20.130658	2026-06-20 11:08:20.130658	\N	\N	Hornet Rolling Papers\n\nSlim, ultra-thin rolling papers designed for a smooth and even burn. Made with lightweight natural paper and natural gum for easy rolling and a secure seal. Clean taste and reliable everyday performance.	\N	t
e7912db5-5ab5-49f0-a7b5-322aa9013aa1	Mascotte original slim	papers	Mascotte Original Slim\n\nPremium slim rolling papers designed for a smooth, even burn and easy rolling. Made from high-quality thin paper with natural gum for a secure seal. Clean taste and reliable performance for everyday use.	100	39	/assets/uploads/462de979.webp	f	2026-06-20 10:55:05.092407	2026-06-20 10:55:05.092407	\N	\N	Mascotte Original Slim\n\nPremium slim rolling papers designed for a smooth, even burn and easy rolling. Made from high-quality thin paper with natural gum for a secure seal. Clean taste and reliable performance for everyday use.	\N	t
d2a3e9e1-4ce2-4252-83b7-60a2fe15f360	Hornet Banana Rolling Papers	papers	Hornet Lemon Rolling Papers\n\nUltra-thin flavored rolling papers with a refreshing lemon aroma. Designed for a smooth, even burn and easy rolling. Made with natural gum for a secure seal and a pleasant smoking experience.\n\nHornet Banana Rolling Papers\n\nUltra-thin flavored rolling papers with a sweet banana aroma. Designed for a smooth, even burn and easy rolling. Made with natural gum for a secure seal and a pleasant smoking experience.	100	20	/assets/uploads/41505214.webp	f	2026-06-20 11:12:46.387019	2026-06-20 11:12:46.387019	\N	\N	Hornet Lemon Rolling Papers\n\nUltra-thin flavored rolling papers with a refreshing lemon aroma. Designed for a smooth, even burn and easy rolling. Made with natural gum for a secure seal and a pleasant smoking experience.\n\nHornet Banana Rolling Papers\n\nUltra-thin flavored rolling papers with a sweet banana aroma. Designed for a smooth, even burn and easy rolling. Made with natural gum for a secure seal and a pleasant smoking experience.	\N	t
09d26389-1b88-4483-b0df-0e74261e2e1d	Super boss joint	pipe		1200	10	/assets/uploads/b46ee0bd.webp	f	2026-06-17 14:25:27.623698	2026-06-17 14:25:27.623698	\N	Super boss joint 	\N	\N	t
f380e877-894a-4179-b1f6-bc0e388cd4bd	Woody	lighter	Lighter 	50	10	/assets/uploads/9148eb35.webp	f	2026-06-21 11:46:44.620922	2026-06-21 11:46:44.620922	\N	\N	\N	\N	t
07faf2bd-a70b-4963-8b05-3530702818f6	Grinder woody weed pecker	grinder	Woody Weed Pecker Grinder – 50mm\n\nPremium 50mm metal grinder featuring the official Woody Weed Pecker design. Sharp teeth, magnetic lid, and durable construction for smooth, effortless grinding. Stylish, reliable, and built for everyday use. 🔥🍃	500	1	/assets/uploads/390d2f4e.webp	f	2026-06-17 10:18:13.560537	2026-06-17 10:18:13.560537	\N	\N	Premium 50mm metal grinder featuring the official Woody Weed Pecker design. Sharp teeth, magnetic lid, and durable construction for smooth, effortless grinding. Stylish, reliable, and built for everyday use. 🔥🍃	\N	t
d7e4f5f8-3a57-49dc-aca1-6142bc7e91ba	Big Bong from Woody	bong		5500	1	/assets/uploads/90b66612.webp	f	2026-10-10 10:32:49.908065	2026-10-10 10:32:49.908065	\N	Big Bong from Woody	\N	\N	t
aa2053f4-f762-4f86-91d8-0501497a2986	Papers with map Koh Phangan	papers		200	3	/assets/uploads/bc351956.webp	f	2026-10-10 10:36:12.679086	2026-10-10 10:36:12.679086	\N	Papers with map Koh Phangan	\N	\N	t
4de40cb3-dffc-4636-ab9b-939ab331ce9f	OCB Papers Original	papers		150	8	/assets/uploads/480a1be1.webp	f	2026-10-10 10:35:19.927416	2026-10-10 10:35:19.927416	\N	OCB Papers Original	\N	\N	t
1924177a-09e1-45ef-8eaf-e9e36dd5702c	MNML So Big Bong	bong		6000	1	/assets/uploads/7cfcb770.webp	f	2026-10-10 10:33:35.360298	2026-10-10 10:33:35.360298	\N	MNML So Big Bong	\N	\N	t
91824631-003e-4a60-ae60-c5b421ddb67a	MNML Bong 	bong		5500	1	/assets/uploads/20847a7a.webp	f	2026-10-10 10:31:55.697978	2026-10-10 10:31:55.697978	\N	MNML Bong 	\N	\N	t
c133222a-8393-4427-8867-38203f3fa26b	Кейс «DAFFY DUCK» для джоинтов и зажигалки	storage	Стильный черный кейс с дерзким принтом. Внутри — вместительное отделение для зажигалки и нескольких скруток. Компактный, практичный и с характером. Идеальный аксессуар для твоих ежедневных ритуалов.\n\n	600	1	/assets/uploads/dc6db7de.webp	f	2026-08-11 14:51:05.441376	2026-08-11 14:51:05.441376	\N	«DAFFY DUCK» Joint & Lighter Case	A sleek black case with a sassy character print. Inside — a spacious compartment for your lighter and several pre-rolls. Compact, practical, and full of attitude. The perfect accessory for your daily rituals.	\N	t
5bc8f0e1-31df-43f3-8d12-0b9a7a0680ef	Кейс «LAZY EYES» для джоинтов и зажигалки	storage	Стильный матовый кейс с расслабленным принтом. Внутри — удобное отделение для зажигалки и пары-тройки скруток. Компактно, незаметно и очень атмосферно. Твой незаменимый спутник.	600	1	/assets/uploads/45e245a7.webp	f	2026-08-11 14:51:44.582141	2026-08-11 14:51:44.582141	\N	«LAZY EYES» Joint & Lighter Case	A sleek matte case with a chill, relaxed print. Inside — a convenient compartment for your lighter and a couple of pre-rolls. Compact, discreet, and highly atmospheric. Your essential everyday companion.	\N	t
\.


--
-- Data for Name: accessory_sets; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.accessory_sets (id, name, description, icon, accessories, total_price, discount_percent, is_available, image_url, is_deal_of_day, created_at, updated_at, name_en, description_en, video_url, garden_eligible) FROM stdin;
\.


--
-- Data for Name: achievements; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.achievements (id, name, description, icon, xp_reward, requirement, category) FROM stdin;
sommelier	Сомелье	Используй сомелье 10 раз	🍷	150	sommelier_uses >= 10	exploration
big-spender	Щедрая душа	Потрать 10000 ฿	💰	400	total_spent >= 10000	spending
referrer	Амбассадор	Пригласи 5 друзей	🤝	250	referrals >= 5	social
night-owl	Ночная сова	Сделай заказ после полуночи	🦉	75	night_order	timing
early-bird	Ранняя пташка	Сделай заказ до 8 утра	🐦	75	early_order	timing
set-lover	Любитель наборов	Закажи 5 разных наборов	🎁	200	unique_sets >= 5	orders
first-order	Первый заказ	Сделай свой первый заказ	🎉	50	orders >= 1	orders
regular	Постоянный клиент	Сделай 5 заказов	🔄	100	orders >= 5	orders
vip	VIP	Сделай 20 заказов	👑	500	orders >= 20	orders
collector	Коллекционер	Попробуй все сорта	🏆	300	unique_strains >= 10	exploration
garden_first_water	First Water	Watered your first plant	💧	10	water_count >= 1	garden
garden_first_harvest	First Harvest	Harvested your first plant	🏆	25	harvest_count >= 1	garden
garden_streak_3	Growing Streak	Watered 3 days in a row	🔥	15	max_streak >= 3	garden
garden_streak_7	Weekly Grower	Watered 7 days in a row	🌿	35	max_streak >= 7	garden
garden_streak_14	Fortnight Farmer	Watered 14 days in a row	🌳	75	max_streak >= 14	garden
garden_harvest_5	Green Thumb	Harvested 5 plants	🧤	50	harvest_count >= 5	garden
garden_harvest_25	Master Grower	Harvested 25 plants	👑	150	harvest_count >= 25	garden
garden_zero_miss	Perfect Grow	Reached harvest without missing a day	⭐	50	max_streak >= total_waters	garden
\.


--
-- Data for Name: admin_audit; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.admin_audit (id, ts, actor, action, target, before_state, after_state, result, channels, ip) FROM stdin;
\.


--
-- Data for Name: admin_tasks; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.admin_tasks (id, task_text, status, admin_telegram_id, admin_username, plan, patch, test_result, deploy_status, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: ar_mark_collections; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.ar_mark_collections (id, telegram_id, ar_mark_id, collected_at, collect_lat, collect_lon, distance_meters, bonus_awarded) FROM stdin;
\.


--
-- Data for Name: ar_marks_daily; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.ar_marks_daily (id, quest_place_id, mark_date, bonus_points, created_at) FROM stdin;
ar-2026-04-12-woody-weed-shop	woody-weed-shop	2026-04-12	50	2026-04-12 15:10:06.8683
ar-2026-04-12-bamboo-hut-market	bamboo-hut-market	2026-04-12	50	2026-04-12 15:10:06.875183
ar-2026-04-12-420-club	420-club	2026-04-12	50	2026-04-12 15:10:06.878954
ar-2026-04-12-amsterdam-viewpoint	amsterdam-viewpoint	2026-04-12	50	2026-04-12 15:10:06.882155
ar-2026-04-12-amsterdam-bar	amsterdam-bar	2026-04-12	50	2026-04-12 15:10:06.885056
ar-2026-04-12-ang-thong-viewpoint	ang-thong-viewpoint	2026-04-12	50	2026-04-12 15:10:06.888166
ar-2026-04-12-ang-thong-marine-park	ang-thong-marine-park	2026-04-12	50	2026-04-12 15:10:06.891186
ar-2026-04-12-ananda-yoga	ananda-yoga	2026-04-12	50	2026-04-12 15:10:06.894244
ar-2026-04-12-asia-blue-scuba	asia-blue-scuba	2026-04-12	50	2026-04-12 15:10:06.897398
ar-2026-04-12-anahata-yoga	anahata-yoga	2026-04-12	50	2026-04-12 15:10:06.900672
ar-2026-04-12-ayurvana-spa	ayurvana-spa	2026-04-12	50	2026-04-12 15:10:06.903698
ar-2026-04-12-anantara-spa	anantara-spa	2026-04-12	50	2026-04-12 15:10:06.906964
ar-2026-04-14-woody-weed-shop	woody-weed-shop	2026-04-14	50	2026-04-14 08:43:28.610038
ar-2026-04-14-420-club	420-club	2026-04-14	50	2026-04-14 08:43:28.667413
ar-2026-04-14-amsterdam-viewpoint	amsterdam-viewpoint	2026-04-14	50	2026-04-14 08:43:28.672048
ar-2026-04-14-amsterdam-bar	amsterdam-bar	2026-04-14	50	2026-04-14 08:43:28.676109
ar-2026-04-14-ang-thong-viewpoint	ang-thong-viewpoint	2026-04-14	50	2026-04-14 08:43:28.687351
ar-2026-04-14-ang-thong-marine-park	ang-thong-marine-park	2026-04-14	50	2026-04-14 08:43:28.691606
ar-2026-04-14-ananda-yoga	ananda-yoga	2026-04-14	50	2026-04-14 08:43:28.701071
ar-2026-04-14-asia-blue-scuba	asia-blue-scuba	2026-04-14	50	2026-04-14 08:43:28.705669
ar-2026-04-14-anahata-yoga	anahata-yoga	2026-04-14	50	2026-04-14 08:43:28.70992
ar-2026-04-14-ayurvana-spa	ayurvana-spa	2026-04-14	50	2026-04-14 08:43:28.713827
ar-2026-04-14-anantara-spa	anantara-spa	2026-04-14	50	2026-04-14 08:43:28.71752
ar-2026-04-14-bamboo-hut-market	bamboo-hut-market	2026-04-14	50	2026-04-14 08:43:28.721698
ar-2026-04-15-woody-weed-shop	woody-weed-shop	2026-04-15	50	2026-04-15 10:50:55.844039
ar-2026-04-15-420-club	420-club	2026-04-15	50	2026-04-15 10:50:55.852422
ar-2026-04-15-amsterdam-viewpoint	amsterdam-viewpoint	2026-04-15	50	2026-04-15 10:50:55.856523
ar-2026-04-15-amsterdam-bar	amsterdam-bar	2026-04-15	50	2026-04-15 10:50:55.859531
ar-2026-04-15-ang-thong-viewpoint	ang-thong-viewpoint	2026-04-15	50	2026-04-15 10:50:55.863362
ar-2026-04-15-ang-thong-marine-park	ang-thong-marine-park	2026-04-15	50	2026-04-15 10:50:55.866883
ar-2026-04-15-ananda-yoga	ananda-yoga	2026-04-15	50	2026-04-15 10:50:55.869853
ar-2026-04-15-asia-blue-scuba	asia-blue-scuba	2026-04-15	50	2026-04-15 10:50:55.872486
ar-2026-04-15-anahata-yoga	anahata-yoga	2026-04-15	50	2026-04-15 10:50:55.875193
ar-2026-04-15-ayurvana-spa	ayurvana-spa	2026-04-15	50	2026-04-15 10:50:55.878239
ar-2026-04-15-anantara-spa	anantara-spa	2026-04-15	50	2026-04-15 10:50:55.881143
ar-2026-04-15-bamboo-hut-market	bamboo-hut-market	2026-04-15	50	2026-04-15 10:50:55.884507
ar-2026-04-17-woody-weed-shop	woody-weed-shop	2026-04-17	50	2026-04-17 14:39:07.315311
ar-2026-04-17-420-club	420-club	2026-04-17	50	2026-04-17 14:39:07.32399
ar-2026-04-17-amsterdam-viewpoint	amsterdam-viewpoint	2026-04-17	50	2026-04-17 14:39:07.327658
ar-2026-04-17-amsterdam-bar	amsterdam-bar	2026-04-17	50	2026-04-17 14:39:07.332097
ar-2026-04-17-ang-thong-viewpoint	ang-thong-viewpoint	2026-04-17	50	2026-04-17 14:39:07.338297
ar-2026-04-17-ang-thong-marine-park	ang-thong-marine-park	2026-04-17	50	2026-04-17 14:39:07.343056
ar-2026-04-17-ananda-yoga	ananda-yoga	2026-04-17	50	2026-04-17 14:39:07.352371
ar-2026-04-17-asia-blue-scuba	asia-blue-scuba	2026-04-17	50	2026-04-17 14:39:07.356253
ar-2026-04-17-anahata-yoga	anahata-yoga	2026-04-17	50	2026-04-17 14:39:07.359781
ar-2026-04-17-ayurvana-spa	ayurvana-spa	2026-04-17	50	2026-04-17 14:39:07.362783
ar-2026-04-17-anantara-spa	anantara-spa	2026-04-17	50	2026-04-17 14:39:07.365995
ar-2026-04-17-bamboo-hut-market	bamboo-hut-market	2026-04-17	50	2026-04-17 14:39:07.369339
ar-2026-04-18-woody-weed-shop	woody-weed-shop	2026-04-18	50	2026-04-17 18:02:28.098577
ar-2026-04-18-420-club	420-club	2026-04-18	50	2026-04-17 18:02:28.111358
ar-2026-04-18-amsterdam-viewpoint	amsterdam-viewpoint	2026-04-18	50	2026-04-17 18:02:28.118277
ar-2026-04-18-amsterdam-bar	amsterdam-bar	2026-04-18	50	2026-04-17 18:02:28.122351
ar-2026-04-18-ang-thong-viewpoint	ang-thong-viewpoint	2026-04-18	50	2026-04-17 18:02:28.126846
ar-2026-04-18-ang-thong-marine-park	ang-thong-marine-park	2026-04-18	50	2026-04-17 18:02:28.133638
ar-2026-04-18-ananda-yoga	ananda-yoga	2026-04-18	50	2026-04-17 18:02:28.137919
ar-2026-04-18-asia-blue-scuba	asia-blue-scuba	2026-04-18	50	2026-04-17 18:02:28.142013
ar-2026-04-18-anahata-yoga	anahata-yoga	2026-04-18	50	2026-04-17 18:02:28.146361
ar-2026-04-18-ayurvana-spa	ayurvana-spa	2026-04-18	50	2026-04-17 18:02:28.150817
ar-2026-04-18-anantara-spa	anantara-spa	2026-04-18	50	2026-04-17 18:02:28.155463
ar-2026-04-18-bamboo-hut-market	bamboo-hut-market	2026-04-18	50	2026-04-17 18:02:28.159826
ar-2026-04-20-woody-weed-shop	woody-weed-shop	2026-04-20	50	2026-04-20 09:18:34.297796
ar-2026-04-20-420-club	420-club	2026-04-20	50	2026-04-20 09:18:34.309484
ar-2026-04-20-amsterdam-viewpoint	amsterdam-viewpoint	2026-04-20	50	2026-04-20 09:18:34.313737
ar-2026-04-20-amsterdam-bar	amsterdam-bar	2026-04-20	50	2026-04-20 09:18:34.317724
ar-2026-04-20-ang-thong-viewpoint	ang-thong-viewpoint	2026-04-20	50	2026-04-20 09:18:34.321619
ar-2026-04-20-ang-thong-marine-park	ang-thong-marine-park	2026-04-20	50	2026-04-20 09:18:34.325438
ar-2026-04-20-ananda-yoga	ananda-yoga	2026-04-20	50	2026-04-20 09:18:34.329235
ar-2026-04-20-asia-blue-scuba	asia-blue-scuba	2026-04-20	50	2026-04-20 09:18:34.333078
ar-2026-04-20-anahata-yoga	anahata-yoga	2026-04-20	50	2026-04-20 09:18:34.337109
ar-2026-04-20-ayurvana-spa	ayurvana-spa	2026-04-20	50	2026-04-20 09:18:34.340965
ar-2026-04-20-anantara-spa	anantara-spa	2026-04-20	50	2026-04-20 09:18:34.345029
ar-2026-04-20-bamboo-hut-market	bamboo-hut-market	2026-04-20	50	2026-04-20 09:18:34.34895
ar-2026-04-21-woody-weed-shop	woody-weed-shop	2026-04-21	50	2026-04-21 05:16:51.649153
ar-2026-04-21-420-club	420-club	2026-04-21	50	2026-04-21 05:16:51.661943
ar-2026-04-21-amsterdam-viewpoint	amsterdam-viewpoint	2026-04-21	50	2026-04-21 05:16:51.66643
ar-2026-04-21-amsterdam-bar	amsterdam-bar	2026-04-21	50	2026-04-21 05:16:51.670585
ar-2026-04-21-ang-thong-viewpoint	ang-thong-viewpoint	2026-04-21	50	2026-04-21 05:16:51.674525
ar-2026-04-21-ang-thong-marine-park	ang-thong-marine-park	2026-04-21	50	2026-04-21 05:16:51.678824
ar-2026-04-21-ananda-yoga	ananda-yoga	2026-04-21	50	2026-04-21 05:16:51.683116
ar-2026-04-21-asia-blue-scuba	asia-blue-scuba	2026-04-21	50	2026-04-21 05:16:51.687336
ar-2026-04-21-anahata-yoga	anahata-yoga	2026-04-21	50	2026-04-21 05:16:51.691202
ar-2026-04-21-ayurvana-spa	ayurvana-spa	2026-04-21	50	2026-04-21 05:16:51.695232
ar-2026-04-21-anantara-spa	anantara-spa	2026-04-21	50	2026-04-21 05:16:51.699156
ar-2026-04-21-bamboo-hut-market	bamboo-hut-market	2026-04-21	50	2026-04-21 05:16:51.703152
ar-2026-04-22-woody-weed-shop	woody-weed-shop	2026-04-22	50	2026-04-22 11:41:26.985951
ar-2026-04-22-420-club	420-club	2026-04-22	50	2026-04-22 11:41:26.998467
ar-2026-04-22-amsterdam-viewpoint	amsterdam-viewpoint	2026-04-22	50	2026-04-22 11:41:27.002917
ar-2026-04-22-amsterdam-bar	amsterdam-bar	2026-04-22	50	2026-04-22 11:41:27.007287
ar-2026-04-22-ang-thong-viewpoint	ang-thong-viewpoint	2026-04-22	50	2026-04-22 11:41:27.011585
ar-2026-04-22-ang-thong-marine-park	ang-thong-marine-park	2026-04-22	50	2026-04-22 11:41:27.015893
ar-2026-04-22-ananda-yoga	ananda-yoga	2026-04-22	50	2026-04-22 11:41:27.020523
ar-2026-04-22-asia-blue-scuba	asia-blue-scuba	2026-04-22	50	2026-04-22 11:41:27.02464
ar-2026-04-22-anahata-yoga	anahata-yoga	2026-04-22	50	2026-04-22 11:41:27.029027
ar-2026-04-22-ayurvana-spa	ayurvana-spa	2026-04-22	50	2026-04-22 11:41:27.033456
ar-2026-04-22-anantara-spa	anantara-spa	2026-04-22	50	2026-04-22 11:41:27.037735
ar-2026-04-22-bamboo-hut-market	bamboo-hut-market	2026-04-22	50	2026-04-22 11:41:27.044708
ar-2026-04-23-woody-weed-shop	woody-weed-shop	2026-04-23	50	2026-04-23 08:55:27.74655
ar-2026-04-23-420-club	420-club	2026-04-23	50	2026-04-23 08:55:27.756557
ar-2026-04-23-amsterdam-viewpoint	amsterdam-viewpoint	2026-04-23	50	2026-04-23 08:55:27.76067
ar-2026-04-23-amsterdam-bar	amsterdam-bar	2026-04-23	50	2026-04-23 08:55:27.764628
ar-2026-04-23-ang-thong-viewpoint	ang-thong-viewpoint	2026-04-23	50	2026-04-23 08:55:27.769708
ar-2026-04-23-ang-thong-marine-park	ang-thong-marine-park	2026-04-23	50	2026-04-23 08:55:27.773825
ar-2026-04-23-ananda-yoga	ananda-yoga	2026-04-23	50	2026-04-23 08:55:27.778144
ar-2026-04-23-asia-blue-scuba	asia-blue-scuba	2026-04-23	50	2026-04-23 08:55:27.782161
ar-2026-04-23-anahata-yoga	anahata-yoga	2026-04-23	50	2026-04-23 08:55:27.786142
ar-2026-04-23-ayurvana-spa	ayurvana-spa	2026-04-23	50	2026-04-23 08:55:27.790103
ar-2026-04-23-anantara-spa	anantara-spa	2026-04-23	50	2026-04-23 08:55:27.794204
ar-2026-04-23-bamboo-hut-market	bamboo-hut-market	2026-04-23	50	2026-04-23 08:55:27.798598
ar-2026-04-24-woody-weed-shop	woody-weed-shop	2026-04-24	50	2026-04-24 13:25:47.794866
ar-2026-04-24-420-club	420-club	2026-04-24	50	2026-04-24 13:25:47.924665
ar-2026-04-24-amsterdam-viewpoint	amsterdam-viewpoint	2026-04-24	50	2026-04-24 13:25:47.929641
ar-2026-04-24-amsterdam-bar	amsterdam-bar	2026-04-24	50	2026-04-24 13:25:47.934714
ar-2026-04-24-ang-thong-viewpoint	ang-thong-viewpoint	2026-04-24	50	2026-04-24 13:25:47.939217
ar-2026-04-24-ang-thong-marine-park	ang-thong-marine-park	2026-04-24	50	2026-04-24 13:25:47.943824
ar-2026-04-24-ananda-yoga	ananda-yoga	2026-04-24	50	2026-04-24 13:25:47.948393
ar-2026-04-24-asia-blue-scuba	asia-blue-scuba	2026-04-24	50	2026-04-24 13:25:47.953233
ar-2026-04-24-anahata-yoga	anahata-yoga	2026-04-24	50	2026-04-24 13:25:47.957992
ar-2026-04-24-ayurvana-spa	ayurvana-spa	2026-04-24	50	2026-04-24 13:25:47.962443
ar-2026-04-24-anantara-spa	anantara-spa	2026-04-24	50	2026-04-24 13:25:47.967427
ar-2026-04-24-bamboo-hut-market	bamboo-hut-market	2026-04-24	50	2026-04-24 13:25:47.972006
ar-2026-04-28-woody-weed-shop	woody-weed-shop	2026-04-28	50	2026-04-27 17:00:31.234745
ar-2026-04-28-420-club	420-club	2026-04-28	50	2026-04-27 17:00:31.246717
ar-2026-04-28-amsterdam-viewpoint	amsterdam-viewpoint	2026-04-28	50	2026-04-27 17:00:31.250107
ar-2026-04-28-amsterdam-bar	amsterdam-bar	2026-04-28	50	2026-04-27 17:00:31.253557
ar-2026-04-28-ang-thong-viewpoint	ang-thong-viewpoint	2026-04-28	50	2026-04-27 17:00:31.257253
ar-2026-04-28-ang-thong-marine-park	ang-thong-marine-park	2026-04-28	50	2026-04-27 17:00:31.261197
ar-2026-04-28-ananda-yoga	ananda-yoga	2026-04-28	50	2026-04-27 17:00:31.264173
ar-2026-04-28-asia-blue-scuba	asia-blue-scuba	2026-04-28	50	2026-04-27 17:00:31.266987
ar-2026-04-28-anahata-yoga	anahata-yoga	2026-04-28	50	2026-04-27 17:00:31.269997
ar-2026-04-28-ayurvana-spa	ayurvana-spa	2026-04-28	50	2026-04-27 17:00:31.273519
ar-2026-04-28-anantara-spa	anantara-spa	2026-04-28	50	2026-04-27 17:00:31.276629
ar-2026-04-28-bamboo-hut-market	bamboo-hut-market	2026-04-28	50	2026-04-27 17:00:31.279498
\.


--
-- Data for Name: bike_service_records; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.bike_service_records (id, bike_unit_id, service_type, current_km, last_service_km, interval_km, next_km, status, recorded_at) FROM stdin;
\.


--
-- Data for Name: bike_units; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.bike_units (id, bike_id, unit_code, model_year, color, km_since_purchase, status, created_at, updated_at) FROM stdin;
af17f202-0cf9-4058-969b-5c0389bfe0d8	08d895f0-9f62-4d73-bbd3-00f8ae88c356	xmax-300-01	2019	blue	\N	available	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
8fb763ca-509d-409e-a56c-6d2164cfcbb7	5a87e105-4c5b-49ba-b267-538529181365	ninja-400-01	2020	\N	\N	available	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
2c8463ae-64db-46b8-8bbd-7264ba1b5d9b	9bab98ec-f64b-4d0a-9189-d9125e291069	adv-350-02	2023	dark grey	\N	available	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
96b9867d-89da-4eff-a7ed-7a34be951ab7	3aa73753-7f1e-458f-bef8-1de2376caa1a	nmax-155-05	\N	grey gold	\N	rented	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
f4e6d6ca-aeb5-40b2-8dc5-1aebd0becca5	53ce0d3a-d8ea-4ffd-870f-6d40457d17c6	cb-300r-01	2018	\N	\N	available	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
45a14d6f-df83-43c0-9da7-a78f626d72d6	3d325c24-d241-4b08-ab54-ef19d27bed77	xadv-750-01	2022	black	\N	rented	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
268c396f-a62e-4248-9b29-e1a3f8932f35	9bab98ec-f64b-4d0a-9189-d9125e291069	adv-350-01	2022	grey	\N	available	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
21a62dce-d66f-44a9-8b29-83c04e25dbc3	08d895f0-9f62-4d73-bbd3-00f8ae88c356	xmax-300-03	2020	grey	\N	available	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
5d747e92-5906-4f2e-b1b4-e39bb71efad7	5d6134ed-a38a-4e91-80bc-3177b707b02c	xmax-300-new-06	2023	\N	\N	available	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
1853edcb-452e-4b7f-94e6-ecc1e8821d4b	2250dc53-78f0-4f37-bbd4-3a8fcf54fa33	mt-03-300-01	2021	blue	\N	rented	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
75bebfa9-778a-4f73-9988-d5a037c9feed	3d325c24-d241-4b08-ab54-ef19d27bed77	xadv-750-02	2022	grey	\N	available	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
e0ec715d-c44d-4070-a36f-5c0e7e344d71	9641eccd-d270-4fe7-b0be-61ff59786ead	cbr-650r-01	2018	\N	\N	available	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
b74049c0-255a-4617-883d-f0eaa5e06083	08d895f0-9f62-4d73-bbd3-00f8ae88c356	xmax-300-02	2019	green	\N	available	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
2b1f15db-19ce-4bd3-99c5-c587a6d7011f	f3556152-f8ad-4b21-b5f7-8d34739e36d5	vulcan-s-650-01	2019	\N	\N	available	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
7974d261-b1be-40f5-8801-0a1e1e0ad3db	5d6134ed-a38a-4e91-80bc-3177b707b02c	xmax-300-new-05	2023	\N	\N	available	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
8f8aa9e9-374a-4176-a190-090773e7776f	5d6134ed-a38a-4e91-80bc-3177b707b02c	xmax-300-new-02	2023	black	\N	available	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
31d86e87-d75e-4cfa-96c8-884ac89ba180	3aa73753-7f1e-458f-bef8-1de2376caa1a	nmax-155-04	\N	green	\N	rented	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
191e50e5-19ee-497c-bce1-d9a17c66b004	3aa73753-7f1e-458f-bef8-1de2376caa1a	nmax-155-09	\N	\N	\N	available	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
028ebb91-de9e-4c7a-a0c1-1b48b2d2ab1c	9bab98ec-f64b-4d0a-9189-d9125e291069	adv-350-05	\N	black gold	\N	available	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
3cbd555c-bae1-44e4-b9da-251ae0fe36c3	3aa73753-7f1e-458f-bef8-1de2376caa1a	nmax-155-10	\N	\N	\N	available	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
ba39e3ef-8179-4d93-9b5d-58a806c34a26	247f50d8-8902-4cee-90f5-618ba2a0cb83	xsr-155-01	2021	black	\N	rented	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
8fbd6161-ffd1-4a53-a940-2337236e901b	9bab98ec-f64b-4d0a-9189-d9125e291069	adv-350-04	2025	light grey	\N	available	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
05f7acc7-fc28-428f-9688-d36c75e78070	3aa73753-7f1e-458f-bef8-1de2376caa1a	nmax-155-01	2020	black gold	\N	rented	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
ad9cadb2-0f0c-474a-96ae-b041d2b21430	3aa73753-7f1e-458f-bef8-1de2376caa1a	nmax-155-07	\N	race	\N	available	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
05b2442e-8e0b-4254-b1d3-239c4abb1edb	3aa73753-7f1e-458f-bef8-1de2376caa1a	nmax-155-03	\N	black	\N	rented	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
42e9669d-4927-431b-9102-0cbe2b521e8b	9bab98ec-f64b-4d0a-9189-d9125e291069	adv-350-03	2024	red	\N	available	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
f7fc7af9-63bd-452a-a457-6189b2d5fbce	5d6134ed-a38a-4e91-80bc-3177b707b02c	xmax-300-new-03	2023	blue	\N	available	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
0b43bfa6-2464-42db-a6d6-39ac2e87b4da	9990d6dd-6805-45d7-939c-fd12e54efcb1	click-125-01	2017	\N	\N	rented	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
a4f1dd84-4133-4942-b91c-074823ab2549	3aa73753-7f1e-458f-bef8-1de2376caa1a	nmax-155-06	\N	grey	\N	available	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
ead24b08-e8fd-4671-96cb-ee6aa5676297	e4db23a3-0850-45eb-88a0-b0890786d928	cb-650r-01	2022	black	\N	available	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
1b8cbd61-5cac-44c5-81f1-54568f349d45	5d6134ed-a38a-4e91-80bc-3177b707b02c	xmax-300-new-01	2023	red gloss	\N	rented	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
3305c0c2-0a3a-4e90-b709-dd42bddbdd97	3aa73753-7f1e-458f-bef8-1de2376caa1a	nmax-155-08	\N	red white	\N	available	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
d86cae3f-3cea-4909-9b4f-72988c3b843f	50c8a477-6177-4d94-abe7-80c0c54fb78a	forza-300-01	2019	white	\N	rented	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
de13f009-209c-445e-af20-5db0578cc52d	3aa73753-7f1e-458f-bef8-1de2376caa1a	nmax-155-02	2021	black green	\N	rented	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
21c3cfcf-863c-4de1-89a9-250feaa5a7d0	5d6134ed-a38a-4e91-80bc-3177b707b02c	xmax-300-new-07	2023	\N	\N	available	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
10d4c254-5674-4202-ad5c-316da16eab99	5d6134ed-a38a-4e91-80bc-3177b707b02c	xmax-300-new-04	2023	brown	\N	available	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
e7511be7-b5f5-43b9-94f4-2e3dafca51b8	247f50d8-8902-4cee-90f5-618ba2a0cb83	xsr-155-02	2021	green	\N	available	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
\.


--
-- Data for Name: bikes; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.bikes (id, key, brand, model, variant_label, class, body, displacement_cc, base_rate_thb_day, deposit_thb, monthly_low_season_thb, sale_price_thb, offered, description_ru, description_en, image_url, sort_order, created_at, updated_at) FROM stdin;
3d325c24-d241-4b08-ab54-ef19d27bed77	xadv-750	Honda	X-ADV 750	\N	scooter	adventure-scooter	750	2788	25000	\N	\N	t	\N	\N	\N	14	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
9990d6dd-6805-45d7-939c-fd12e54efcb1	click-125	Honda	Click 125	\N	scooter	scooter	125	\N	\N	\N	\N	f	\N	\N	\N	1	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
f3556152-f8ad-4b21-b5f7-8d34739e36d5	vulcan-s-650	Kawasaki	Vulcan S 650	\N	motorcycle	cruiser	650	1798	20000	19900	\N	t	\N	\N	\N	13	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
2250dc53-78f0-4f37-bbd4-3a8fcf54fa33	mt-03-300	Yamaha	MT-03	\N	motorcycle	naked	300	1090	15000	10990	\N	t	\N	\N	\N	6	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
5d6134ed-a38a-4e91-80bc-3177b707b02c	xmax-300-new	Yamaha	XMAX 300	NEW 2023+	scooter	maxi-scooter	300	939	7000	9900	\N	t	\N	\N	\N	8	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
53ce0d3a-d8ea-4ffd-870f-6d40457d17c6	cb-300r	Honda	CB300R	\N	motorcycle	naked	300	890	15000	9900	\N	t	\N	\N	\N	4	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
9641eccd-d270-4fe7-b0be-61ff59786ead	cbr-650r	Honda	CBR650R	\N	motorcycle	sport	650	1798	20000	19900	\N	t	\N	\N	\N	12	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
e4db23a3-0850-45eb-88a0-b0890786d928	cb-650r	Honda	CB650R	\N	motorcycle	naked	650	1798	20000	19900	\N	t	\N	\N	\N	11	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
08d895f0-9f62-4d73-bbd3-00f8ae88c356	xmax-300	Yamaha	XMAX 300	pre-2023	scooter	maxi-scooter	300	790	5000	8900	\N	t	\N	\N	\N	7	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
3aa73753-7f1e-458f-bef8-1de2376caa1a	nmax-155	Yamaha	NMAX 155	\N	scooter	scooter	155	449	3000	5000	\N	t	\N	\N	\N	2	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
247f50d8-8902-4cee-90f5-618ba2a0cb83	xsr-155	Yamaha	XSR 155	\N	motorcycle	naked	155	590	7000	6490	\N	t	\N	\N	\N	3	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
50c8a477-6177-4d94-abe7-80c0c54fb78a	forza-300	Honda	Forza 300	\N	scooter	maxi-scooter	300	690	5000	7900	\N	t	\N	\N	\N	5	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
9bab98ec-f64b-4d0a-9189-d9125e291069	adv-350	Honda	ADV 350	\N	scooter	adventure-scooter	350	998	7000	10900	\N	t	\N	\N	\N	9	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
5a87e105-4c5b-49ba-b267-538529181365	ninja-400	Kawasaki	Ninja 400	\N	motorcycle	sport	400	1185	20000	11900	\N	t	\N	\N	\N	10	2026-09-13 11:49:12.100215+00	2026-09-13 11:49:12.100215+00
\.


--
-- Data for Name: block_history; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.block_history (id, created_at, telegram_id, action, reason, actor_admin_id) FROM stdin;
\.


--
-- Data for Name: bonus_transactions; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.bonus_transactions (id, telegram_id, amount, tx_type, description, related_order_id, created_at) FROM stdin;
335f58db-b681-44ed-8079-38f8957e08bc	565855709	2	order_cashback	Cashback 2% for order 901554af-75d1-49f2-bbbd-0d57ba923714	901554af-75d1-49f2-bbbd-0d57ba923714	2026-08-10 11:48:27.46559+00
\.


--
-- Data for Name: cart_items; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.cart_items (id, cart_id, kind, catalog_id, quantity, unit_price, name, image_url, created_at, updated_at, rental_start, rental_end) FROM stdin;
\.


--
-- Data for Name: carts; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.carts (id, telegram_id, created_at, updated_at, expires_at, reminder_sent_at, reminder_count, reminder_variant, start_param, first_reminder_sent_at) FROM stdin;
1485449e-e523-4be4-9848-aefd9e5daf71	144022504	2026-08-07 16:55:29.0013+00	2026-08-07 16:55:29.001301+00	2026-09-06 16:55:29.001301+00	\N	0	v1	\N	\N
8b669217-29f2-455e-b8a4-5a81871b451f	8420420131	2026-08-07 17:07:08.642928+00	2026-08-07 17:07:08.642929+00	2026-09-06 17:07:08.642929+00	\N	0	v1	\N	\N
d1d9af30-e449-4bcb-a771-e770e9875830	409972991	2026-08-07 19:04:17.158814+00	2026-08-07 19:04:17.158816+00	2026-09-06 19:04:17.158816+00	\N	0	v1	\N	\N
194167b4-ece4-4a87-b22b-9ca3aab1344a	311668439	2026-08-08 13:44:35.276879+00	2026-08-08 13:44:35.276879+00	2026-09-07 13:44:35.276879+00	\N	0	v1	\N	\N
79bf434d-51da-4fcd-bfc6-142e5cd329ab	8106042855	2026-08-08 14:33:51.331742+00	2026-08-08 14:33:51.331742+00	2026-09-07 14:33:51.331742+00	\N	0	v1	\N	\N
e7985743-f671-4312-b822-478b1fcc2f46	7738578804	2026-08-09 11:58:12.393696+00	2026-08-09 11:58:12.393696+00	2026-09-08 11:58:12.393696+00	\N	0	v1	\N	\N
3e388d24-a226-4db9-92f0-1ea05154b291	6596858482	2026-08-09 15:09:59.997267+00	2026-08-09 15:09:59.997267+00	2026-09-08 15:09:59.997267+00	\N	0	v1	\N	\N
800ae7a6-363c-4bf6-b812-da58b5667a0c	318487400	2026-08-09 15:25:48.523211+00	2026-08-09 15:25:48.523211+00	2026-09-08 15:25:48.523211+00	\N	0	v1	\N	\N
bb9b3623-e5e8-44c4-93c1-e4159ec7654d	5879117743	2026-08-09 16:03:38.775837+00	2026-08-09 16:03:38.775837+00	2026-09-08 16:03:38.775837+00	\N	0	v1	\N	\N
75b868cc-ac5d-4681-8150-5448ea19bab0	565855709	2026-08-09 16:06:39.91151+00	2026-08-09 16:06:39.91151+00	2026-09-08 16:06:39.91151+00	\N	0	v1	\N	\N
4087ac7a-6a87-4d73-bfca-e9d9d852a738	468902464	2026-08-09 16:22:20.937658+00	2026-08-09 16:22:20.937658+00	2026-09-08 16:22:20.937658+00	\N	0	v1	\N	\N
832b0a98-140f-492b-8995-60c50d6dcb46	5106398937	2026-08-09 18:19:17.071917+00	2026-08-09 18:19:17.071917+00	2026-09-08 18:19:17.071917+00	\N	0	v1	\N	\N
55948b99-3498-40ba-a2d6-15836040982d	7592200598	2026-08-09 18:19:43.10983+00	2026-08-09 18:19:43.10983+00	2026-09-08 18:19:43.10983+00	\N	0	v1	\N	\N
22539559-8a77-4e53-80fc-71575066b37b	688934363	2026-08-10 01:53:32.241352+00	2026-08-10 01:53:32.241352+00	2026-09-09 01:53:32.241352+00	\N	0	v1	\N	\N
33cb8951-e615-456d-8606-b50e468c6386	901033877	2026-08-10 02:06:11.3875+00	2026-08-10 02:06:11.3875+00	2026-09-09 02:06:11.3875+00	\N	0	v1	\N	\N
f41b4ad5-7950-4e34-8707-836ce7b79ea1	671473327	2026-08-10 06:43:29.968096+00	2026-08-10 06:43:29.968096+00	2026-09-09 06:43:29.968096+00	\N	0	v1	\N	\N
175e5f63-7f52-4350-98f5-bef4d80fcd0f	284352897	2026-08-10 06:45:37.68764+00	2026-08-10 06:45:37.68764+00	2026-09-09 06:45:37.68764+00	\N	0	v1	\N	\N
0d0b0535-3991-4a62-b504-d50456d21dc7	453275682	2026-08-10 09:13:06.343052+00	2026-08-10 09:13:06.343052+00	2026-09-09 09:13:06.343052+00	\N	0	v1	\N	\N
4f9830af-6a8f-47b3-9599-977942cf13af	242699402	2026-08-10 09:17:25.676979+00	2026-08-10 09:17:25.676979+00	2026-09-09 09:17:25.676979+00	\N	0	v1	\N	\N
2d2f3ad9-65f2-48d7-9268-4227889a7e61	805063582	2026-08-10 09:20:26.2502+00	2026-08-10 09:20:26.2502+00	2026-09-09 09:20:26.2502+00	\N	0	v1	\N	\N
a6d8a060-5f6f-464f-9697-c5aacbf6d60e	56624040	2026-08-10 09:31:36.3366+00	2026-08-10 09:31:36.3366+00	2026-09-09 09:31:36.3366+00	\N	0	v1	\N	\N
d4ca9911-3082-49b1-9f01-282297adf3a2	8143115922	2026-08-10 09:59:42.012457+00	2026-08-10 09:59:42.012457+00	2026-09-09 09:59:42.012457+00	\N	0	v1	\N	\N
3229a4fe-e5ce-4340-8038-ed2854b78908	134224325	2026-08-10 10:18:00.32471+00	2026-08-10 10:18:00.32471+00	2026-09-09 10:18:00.32471+00	\N	0	v1	\N	\N
31397fbb-4c9c-449c-981a-e22b79590dea	217642167	2026-08-10 13:16:43.330083+00	2026-08-10 13:16:43.330083+00	2026-09-09 13:16:43.330083+00	\N	0	v1	\N	\N
207aacb6-2979-4929-a3fa-afbdc324684a	1885916984	2026-08-10 15:13:27.374694+00	2026-08-10 15:13:27.374694+00	2026-09-09 15:13:27.374694+00	\N	0	v1	\N	\N
0976380b-d2c5-46da-9778-ad61eb4d09fb	334378941	2026-08-11 01:26:13.586153+00	2026-08-11 01:26:13.586153+00	2026-09-10 01:26:13.586153+00	\N	0	v1	\N	\N
62688519-0e5e-4cf8-8542-aebc6d874c7e	97464400	2026-08-11 05:22:55.750354+00	2026-08-11 05:22:55.750354+00	2026-09-10 05:22:55.750354+00	\N	0	v1	\N	\N
98377d7f-ee75-4aa6-b46f-0b1d019bd195	435572800	2026-08-11 10:57:27.63477+00	2026-08-11 10:57:27.63477+00	2026-09-10 10:57:27.63477+00	\N	0	v1	\N	\N
dc649249-29f5-42fd-8bbe-9c73c89de540	229866794	2026-08-12 09:43:06.233574+00	2026-08-12 09:43:06.233574+00	2026-09-11 09:43:06.233574+00	\N	0	v1	\N	\N
804732d3-5918-4922-a66c-11ad468ea148	250330133	2026-08-12 09:50:03.609627+00	2026-08-12 09:50:03.609627+00	2026-09-11 09:50:03.609627+00	\N	0	v1	\N	\N
28d39ccd-4e8b-4581-8edd-d1bb7314aecb	445951329	2026-08-13 14:46:35.992939+00	2026-08-13 14:46:35.992939+00	2026-09-12 14:46:35.992939+00	\N	0	v1	\N	\N
75ccad0f-1add-4188-9a33-3c56d123d8db	554155126	2026-08-13 21:03:55.897743+00	2026-08-13 21:03:55.897743+00	2026-09-12 21:03:55.897743+00	\N	0	v1	\N	\N
a2a46b81-ddd0-47da-980a-9426f893dfb4	944399124	2026-08-14 04:27:29.616652+00	2026-08-14 04:27:29.616652+00	2026-09-13 04:27:29.616652+00	\N	0	v1	\N	\N
b50afccb-dfb0-4b74-bb45-301d1ea3e49e	1671143737	2026-08-17 12:31:09.443902+00	2026-08-17 12:31:09.443902+00	2026-09-16 12:31:09.443902+00	\N	0	v1	\N	\N
7026c528-b3f3-4edc-bcfd-05ea074fb06a	1464330678	2026-08-18 04:09:11.291741+00	2026-08-18 04:09:11.291741+00	2026-09-17 04:09:11.291741+00	\N	0	v1	\N	\N
d8df7bbd-d1d2-4334-84ea-44c4034cf594	88675577	2026-08-18 13:56:03.578652+00	2026-08-18 13:56:03.578652+00	2026-09-17 13:56:03.578652+00	\N	0	v1	\N	\N
00c99511-7199-49ed-b998-c908d99ef126	764886234	2026-08-20 04:29:50.37109+00	2026-08-20 04:29:50.37109+00	2026-09-19 04:29:50.37109+00	\N	0	v1	\N	\N
0e46a1b9-f96a-4aa0-ae8f-f0265dab3250	142190129	2026-08-20 05:17:25.106616+00	2026-08-20 05:17:25.106616+00	2026-09-19 05:17:25.106616+00	\N	0	v1	\N	\N
75817886-c4f3-4658-9363-a1e5f0062850	459617908	2026-08-20 05:50:05.394615+00	2026-08-20 05:50:05.394615+00	2026-09-19 05:50:05.394615+00	\N	0	v1	\N	\N
b01dd37b-de63-4690-bf72-78221ab777bd	869487858	2026-08-20 08:37:52.441463+00	2026-08-20 08:37:52.441463+00	2026-09-19 08:37:52.441463+00	\N	0	v1	\N	\N
1a40aa51-94b3-491f-bd23-67e1c5a6467c	8243862762	2026-08-20 09:10:04.815221+00	2026-08-20 09:10:04.815221+00	2026-09-19 09:10:04.815221+00	\N	0	v1	\N	\N
f7c2d4a9-1e6b-430d-a446-4a332eacc4de	220932098	2026-08-20 10:27:30.642119+00	2026-08-20 10:27:30.642119+00	2026-09-19 10:27:30.642119+00	\N	0	v1	\N	\N
fbddf89f-ef8a-4d44-9a4e-72293dc7a866	342257832	2026-08-20 10:43:34.043273+00	2026-08-20 10:43:34.043273+00	2026-09-19 10:43:34.043273+00	\N	0	v1	\N	\N
3c67b10a-7af1-44a7-af1e-cad409c33a01	1022184	2026-08-20 17:08:16.05945+00	2026-08-20 17:08:16.05945+00	2026-09-19 17:08:16.05945+00	\N	0	v1	\N	\N
0555a275-80ad-4359-97e8-3d6c2aa51e03	1276268856	2026-08-21 04:23:06.15927+00	2026-08-21 04:23:06.15927+00	2026-09-20 04:23:06.15927+00	\N	0	v1	\N	\N
23dfdd70-8dec-4b71-8914-93a73b7244d0	706593119	2026-08-21 10:16:58.939694+00	2026-08-21 10:16:58.939694+00	2026-09-20 10:16:58.939694+00	\N	0	v1	\N	\N
b69b8bb8-861b-4101-9050-31dc08a82403	252963859	2026-08-21 10:36:40.998733+00	2026-08-21 10:36:40.998733+00	2026-09-20 10:36:40.998733+00	\N	0	v1	\N	\N
839c60f4-6607-4252-869f-a5e09dd89693	5559516986	2026-08-21 15:02:18.175758+00	2026-08-21 15:02:18.175758+00	2026-09-20 15:02:18.175758+00	\N	0	v1	\N	\N
6ec217cd-9068-4225-be71-45a6efb83995	352344391	2026-08-23 13:00:17.785972+00	2026-08-23 13:00:17.785972+00	2026-09-22 13:00:17.785972+00	\N	0	v1	\N	\N
b2707c72-08de-4725-9bca-3da1d9c88491	428503959	2026-08-23 14:57:09.97473+00	2026-08-23 14:57:09.97473+00	2026-09-22 14:57:09.97473+00	\N	0	v1	\N	\N
e95646cd-b71f-4812-ab5b-a2bf89d0b7e5	8357233221	2026-08-23 15:26:58.699057+00	2026-08-23 15:26:58.699057+00	2026-09-22 15:26:58.699057+00	\N	0	v1	\N	\N
c61cee03-07df-4aca-828c-230b70a2d371	8896834648	2026-08-23 15:30:32.044491+00	2026-08-23 15:30:32.044491+00	2026-09-22 15:30:32.044491+00	\N	0	v1	\N	\N
6849ae01-786f-4ada-bc1a-103d7e356bc1	8570682718	2026-08-24 13:05:13.534691+00	2026-08-24 13:05:13.534691+00	2026-09-23 13:05:13.534691+00	\N	0	v1	\N	\N
20094fa9-b7a0-4b2c-b8fc-df7354a32612	210052469	2026-08-25 13:35:40.405742+00	2026-08-25 13:35:40.405742+00	2026-09-24 13:35:40.405742+00	\N	0	v1	\N	\N
01e3d14e-4695-4e9a-b8c5-847333783b68	23520120	2026-08-25 14:36:15.713625+00	2026-08-25 14:36:15.713625+00	2026-09-24 14:36:15.713625+00	\N	0	v1	\N	\N
aac4971a-95fb-4b79-8838-073c0421667e	586765569	2026-08-25 15:58:02.791436+00	2026-08-25 15:58:02.791436+00	2026-09-24 15:58:02.791436+00	\N	0	v1	\N	\N
3ec21d4d-51e5-479c-be9f-64c2ecdf3697	272687906	2026-08-26 06:02:45.136463+00	2026-08-26 06:02:45.136463+00	2026-09-25 06:02:45.136463+00	\N	0	v1	\N	\N
a0427364-ada8-4572-a606-dfbbda3324ad	170424279	2026-08-26 06:47:34.989102+00	2026-08-26 06:47:34.989102+00	2026-09-25 06:47:34.989102+00	\N	0	v1	\N	\N
9b55ad63-1537-4c79-990e-22abf18bc14f	68913625	2026-08-26 07:20:56.875814+00	2026-08-26 07:20:56.875814+00	2026-09-25 07:20:56.875814+00	\N	0	v1	\N	\N
5fcbfaa6-d46d-41ef-b0e7-3fd3a04e6e49	6179488801	2026-08-27 07:28:07.997919+00	2026-08-27 07:28:07.997919+00	2026-09-26 07:28:07.997919+00	\N	0	v1	\N	\N
f1686ebc-0fcd-4289-b9a6-9cfeac890ede	1036595048	2026-08-27 14:38:49.429941+00	2026-08-27 14:38:49.429941+00	2026-09-26 14:38:49.429941+00	\N	0	v1	\N	\N
edcb12fb-a6cf-4ba2-a3de-8a8f8f907928	479975306	2026-08-27 17:35:47.750844+00	2026-08-27 17:35:47.750844+00	2026-09-26 17:35:47.750844+00	\N	0	v1	\N	\N
99639f51-e765-4484-89fe-ad0b0f43bae5	982576023	2026-08-28 04:00:19.19421+00	2026-08-28 04:00:19.19421+00	2026-09-27 04:00:19.19421+00	\N	0	v1	\N	\N
bd364eed-e80d-4fed-b571-323f1fbc1947	6264749288	2026-08-28 15:07:48.8795+00	2026-08-28 15:07:48.8795+00	2026-09-27 15:07:48.8795+00	\N	0	v1	\N	\N
acad4364-d146-47b9-89f3-c29b41cb7cbb	215512576	2026-08-31 09:19:32.689221+00	2026-08-31 09:19:32.689221+00	2026-09-30 09:19:32.689221+00	\N	0	v1	\N	\N
a6953913-4799-4bcc-8bd4-ccb1af3cdde3	2470029	2026-09-07 02:02:40.469672+00	2026-09-07 02:02:40.469672+00	2026-10-07 02:02:40.469672+00	\N	0	v1	\N	\N
ecdf9eb0-534c-4e15-abae-1333e4aa0d02	103850635	2026-09-07 11:26:32.295036+00	2026-09-07 11:26:32.295036+00	2026-10-07 11:26:32.295036+00	\N	0	v1	\N	\N
55f13b0e-a126-4b0e-bca8-4f89286bb6ed	1697882482	2026-09-07 20:11:38.025874+00	2026-09-07 20:11:38.025874+00	2026-10-07 20:11:38.025874+00	\N	0	v1	\N	\N
0d2a6273-36a1-4afb-9b52-279d641a4b30	6571881707	2026-09-09 11:52:31.091703+00	2026-09-09 11:52:31.091703+00	2026-10-09 11:52:31.091703+00	\N	0	v1	\N	\N
0a08f390-78e4-4e5d-b1a5-cf6181f6b8e2	1416751909	2026-09-09 16:31:57.202711+00	2026-09-09 16:31:57.202711+00	2026-10-09 16:31:57.202711+00	\N	0	v1	\N	\N
75600aed-e16e-409d-8484-677a1c618457	1005085602	2026-09-18 10:37:51.86963+00	2026-09-18 10:37:51.86963+00	2026-10-18 10:37:51.86963+00	\N	0	v1	\N	\N
7079d329-2989-4b03-8b90-5124122c9ccd	205563889	2026-09-19 01:30:30.371677+00	2026-09-19 01:30:30.371677+00	2026-10-19 01:30:30.371677+00	\N	0	v1	\N	\N
8b122da4-09a1-4355-84ca-0c7bec3db296	635651868	2026-09-19 09:27:13.672446+00	2026-09-19 09:27:13.672446+00	2026-10-19 09:27:13.672446+00	\N	0	v1	\N	\N
7441edb3-65ca-4ea0-82f3-55508d9f0c8a	90197648	2026-09-19 11:06:21.463162+00	2026-09-19 11:06:21.463162+00	2026-10-19 11:06:21.463162+00	\N	0	v1	\N	\N
d0183406-1c49-4377-bcf3-57b508d0ec64	830744943	2026-09-19 13:20:22.914897+00	2026-09-19 13:20:22.914897+00	2026-10-19 13:20:22.914897+00	\N	0	v1	\N	\N
c409f9e5-036a-43ce-b49b-564c605d5d93	5537051407	2026-09-20 05:40:56.330924+00	2026-09-20 05:40:56.330924+00	2026-10-20 05:40:56.330924+00	\N	0	v1	\N	\N
e668ffed-0d8b-4f09-ba55-2683e59bbd54	8827038649	2026-09-22 05:55:10.662375+00	2026-09-22 05:55:10.662375+00	2026-10-22 05:55:10.662375+00	\N	0	v1	\N	\N
a83ffb07-4efb-4ba9-85ca-f35e03fc52c2	36445446	2026-09-23 09:06:38.945568+00	2026-09-23 09:06:38.945568+00	2026-10-23 09:06:38.945568+00	\N	0	v1	\N	\N
87b01c9c-f3fa-46a4-85d0-f2aa0df6c264	1406693245	2026-09-24 08:27:22.960163+00	2026-09-24 08:27:22.960163+00	2026-10-24 08:27:22.960163+00	\N	0	v1	\N	\N
81050097-9794-4855-a9d6-8e1314d5f89f	5976826667	2026-09-25 12:37:13.169022+00	2026-09-25 12:37:13.169022+00	2026-10-25 12:37:13.169022+00	\N	0	v1	\N	\N
597aebf0-90ca-4a4e-8f07-2a28535a89a6	8016439369	2026-09-27 07:13:41.581102+00	2026-09-27 07:13:41.581102+00	2026-10-27 07:13:41.581102+00	\N	0	v1	\N	\N
35abbc13-bcd8-4fdd-8551-f654f203afcf	8778306858	2026-09-27 16:21:52.240959+00	2026-09-27 16:21:52.240959+00	2026-10-27 16:21:52.240959+00	\N	0	v1	\N	\N
465ec72b-6707-45ad-a722-0faac3455f00	7673883710	2026-10-02 11:07:55.807095+00	2026-10-02 11:07:55.807095+00	2026-11-01 11:07:55.807095+00	\N	0	v1	\N	\N
b5fe6a29-c0e3-490b-986c-e7eeb0771d09	8994710774	2026-10-04 10:25:13.515761+00	2026-10-04 10:25:13.515761+00	2026-11-03 10:25:13.515761+00	\N	0	v1	\N	\N
11119d5a-3bda-4412-a150-b39e48ea8979	8886835967	2026-10-08 14:46:13.576127+00	2026-10-08 14:46:13.576127+00	2026-11-07 14:46:13.576127+00	\N	0	v1	\N	\N
93cdac7e-cff3-49d9-9db2-5bf66d8ff3cc	417055688	2026-10-12 08:55:16.736269+00	2026-10-12 08:55:16.736269+00	2026-11-11 08:55:16.736269+00	\N	0	v1	\N	\N
35e1f780-cd05-4838-bfde-7cfcf87c3fec	8536366935	2026-10-14 08:16:04.64601+00	2026-10-14 08:16:04.64601+00	2026-11-13 08:16:04.64601+00	\N	0	v1	\N	\N
1965259c-6983-4afb-870d-3f3d93f78cbc	468967673	2026-10-17 08:58:02.064775+00	2026-10-17 08:58:02.064775+00	2026-11-16 08:58:02.064775+00	\N	0	v1	\N	\N
00ff4042-cb59-46ba-97d4-cd517c75041d	568430382	2026-11-03 13:51:44.312826+00	2026-11-03 13:51:44.312826+00	2026-12-03 13:51:44.312826+00	\N	0	v1	\N	\N
af868ad7-020a-48c5-b470-c03a7f934be7	474483037	2026-12-15 04:27:06.662066+00	2026-12-15 04:27:06.662066+00	2027-01-14 04:27:06.662066+00	\N	0	v1	\N	\N
\.


--
-- Data for Name: class_discounts; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.class_discounts (class, discount) FROM stdin;
scooter	0.25
motorcycle	0.15
\.


--
-- Data for Name: client_error_logs; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.client_error_logs (id, source, message_hash, message, stack, url_path, user_agent, telegram_id, occurred_at) FROM stdin;
1	unknown	92313f60feac1b0b08b3db31190943045ac7e4c85e19c486b378460606c5a170	Unknown error at :0:0	\N	/cart	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-09 12:28:59.142254+00
2	unknown	92313f60feac1b0b08b3db31190943045ac7e4c85e19c486b378460606c5a170	Unknown error at :0:0	\N	/cart	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-09 12:29:10.636909+00
3	unknown	92313f60feac1b0b08b3db31190943045ac7e4c85e19c486b378460606c5a170	Unknown error at :0:0	\N	/cart	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-09 12:29:11.472483+00
4	unknown	92313f60feac1b0b08b3db31190943045ac7e4c85e19c486b378460606c5a170	Unknown error at :0:0	\N	/cart	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-09 12:29:12.301235+00
5	unknown	92313f60feac1b0b08b3db31190943045ac7e4c85e19c486b378460606c5a170	Unknown error at :0:0	\N	/cart	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-09 13:48:07.454746+00
6	unknown	92313f60feac1b0b08b3db31190943045ac7e4c85e19c486b378460606c5a170	Unknown error at :0:0	\N	/cart	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-09 13:48:07.455939+00
7	unknown	92313f60feac1b0b08b3db31190943045ac7e4c85e19c486b378460606c5a170	Unknown error at :0:0	\N	/cart	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-09 13:48:11.550991+00
8	unknown	92313f60feac1b0b08b3db31190943045ac7e4c85e19c486b378460606c5a170	Unknown error at :0:0	\N	/cart	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-09 13:48:11.56825+00
9	unknown	92313f60feac1b0b08b3db31190943045ac7e4c85e19c486b378460606c5a170	Unknown error at :0:0	\N	/cart	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-09 13:48:20.751838+00
10	unknown	92313f60feac1b0b08b3db31190943045ac7e4c85e19c486b378460606c5a170	Unknown error at :0:0	\N	/cart	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-09 13:48:20.768994+00
11	unknown	92313f60feac1b0b08b3db31190943045ac7e4c85e19c486b378460606c5a170	Unknown error at :0:0	\N	/cart	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-09 14:16:59.729353+00
12	unknown	92313f60feac1b0b08b3db31190943045ac7e4c85e19c486b378460606c5a170	Unknown error at :0:0	\N	/cart	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-10 07:55:40.87824+00
13	unknown	92313f60feac1b0b08b3db31190943045ac7e4c85e19c486b378460606c5a170	Unknown error at :0:0	\N	/cart	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-10 10:32:04.116737+00
14	unknown	d2985bc8501c69b253975455368871d1d59bb02c8dd7740d391a4bd3fe2c0a81	RuntimeError: Unreachable code should not be executed (evaluating 'wasm.__wasm_bindgen_func_elem_13294(arg0, arg1, addBorrowedObject(arg2))') at https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-814356ab39c880e6.js:1410:44	22917@wasm-function[22917]\n22886@wasm-function[22886]\n20320@wasm-function[20320]\n3508@wasm-function[3508]\n8479@wasm-function[8479]\n22507@wasm-function[22507]\n16709@wasm-function[16709]\n14556@wasm-function[14556]\n9782@wasm-function[9782]\n11110@wasm-function[11110]\n13959@wasm-function[13959]\n1150@wasm-function[1150]\n13983@wasm-function[13983]\n__wasm_bindgen_func_elem_13294@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-814356ab39c880e6.js:1410:44\nreal@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-814356ab39c880e6.js:1627:21\ndispatchEvent@[native code]\nonTick@\nframe@https://woody-weed-bot-production-370f.up.railway.app/assets/game/skate.js:671:22	/garden	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-12 14:51:31.224287+00
15	unknown	d2985bc8501c69b253975455368871d1d59bb02c8dd7740d391a4bd3fe2c0a81	RuntimeError: Unreachable code should not be executed (evaluating 'wasm.__wasm_bindgen_func_elem_13294(arg0, arg1, addBorrowedObject(arg2))') at https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-814356ab39c880e6.js:1410:44	22917@wasm-function[22917]\n22886@wasm-function[22886]\n20320@wasm-function[20320]\n3508@wasm-function[3508]\n8479@wasm-function[8479]\n22507@wasm-function[22507]\n16709@wasm-function[16709]\n14556@wasm-function[14556]\n9782@wasm-function[9782]\n11110@wasm-function[11110]\n13959@wasm-function[13959]\n1150@wasm-function[1150]\n13983@wasm-function[13983]\n__wasm_bindgen_func_elem_13294@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-814356ab39c880e6.js:1410:44\nreal@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-814356ab39c880e6.js:1627:21\ndispatchEvent@[native code]\nonTick@\nframe@https://woody-weed-bot-production-370f.up.railway.app/assets/game/skate.js:671:22	/garden	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-12 14:51:31.245543+00
16	unknown	d2985bc8501c69b253975455368871d1d59bb02c8dd7740d391a4bd3fe2c0a81	RuntimeError: Unreachable code should not be executed (evaluating 'wasm.__wasm_bindgen_func_elem_13294(arg0, arg1, addBorrowedObject(arg2))') at https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-814356ab39c880e6.js:1410:44	22917@wasm-function[22917]\n22886@wasm-function[22886]\n20320@wasm-function[20320]\n3508@wasm-function[3508]\n8479@wasm-function[8479]\n22507@wasm-function[22507]\n16709@wasm-function[16709]\n14556@wasm-function[14556]\n9782@wasm-function[9782]\n@wasm-function[11110]\n@wasm-function[13959]\n1150@wasm-function[1150]\n13983@wasm-function[13983]\n__wasm_bindgen_func_elem_13294@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-814356ab39c880e6.js:1410:44\nreal@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-814356ab39c880e6.js:1627:21\ndispatchEvent@[native code]\nonTick@\nframe@https://woody-weed-bot-production-370f.up.railway.app/assets/game/skate.js:671:22	/garden	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-12 14:51:31.250485+00
78	unknown	6575abdfeb06760f6d0164629e24c28ba1d791b8434f6d4b0acc740e9a45d167	NotSupportedError: The operation is not supported.	\N	/menu	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-11-03 11:16:35.126162+00
17	unknown	d2985bc8501c69b253975455368871d1d59bb02c8dd7740d391a4bd3fe2c0a81	RuntimeError: Unreachable code should not be executed (evaluating 'wasm.__wasm_bindgen_func_elem_13294(arg0, arg1, addBorrowedObject(arg2))') at https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-814356ab39c880e6.js:1410:44	22917@wasm-function[22917]\n22886@wasm-function[22886]\n20320@wasm-function[20320]\n3508@wasm-function[3508]\n8479@wasm-function[8479]\n22507@wasm-function[22507]\n16709@wasm-function[16709]\n14556@wasm-function[14556]\n9782@wasm-function[9782]\n@wasm-function[11110]\n@wasm-function[13959]\n1150@wasm-function[1150]\n13983@wasm-function[13983]\n__wasm_bindgen_func_elem_13294@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-814356ab39c880e6.js:1410:44\nreal@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-814356ab39c880e6.js:1627:21\ndispatchEvent@[native code]\nonTick@\nframe@https://woody-weed-bot-production-370f.up.railway.app/assets/game/skate.js:671:22	/garden	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-12 14:51:31.280852+00
18	unknown	d2985bc8501c69b253975455368871d1d59bb02c8dd7740d391a4bd3fe2c0a81	RuntimeError: Unreachable code should not be executed (evaluating 'wasm.__wasm_bindgen_func_elem_13294(arg0, arg1, addBorrowedObject(arg2))') at https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-814356ab39c880e6.js:1410:44	22917@wasm-function[22917]\n22886@wasm-function[22886]\n20320@wasm-function[20320]\n3508@wasm-function[3508]\n8479@wasm-function[8479]\n22507@wasm-function[22507]\n16709@wasm-function[16709]\n14556@wasm-function[14556]\n9782@wasm-function[9782]\n@wasm-function[11110]\n@wasm-function[13959]\n1150@wasm-function[1150]\n13983@wasm-function[13983]\n__wasm_bindgen_func_elem_13294@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-814356ab39c880e6.js:1410:44\nreal@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-814356ab39c880e6.js:1627:21\ndispatchEvent@[native code]\nonTick@\nframe@https://woody-weed-bot-production-370f.up.railway.app/assets/game/skate.js:671:22	/garden	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-12 14:51:31.285424+00
19	unknown	d2985bc8501c69b253975455368871d1d59bb02c8dd7740d391a4bd3fe2c0a81	RuntimeError: Unreachable code should not be executed (evaluating 'wasm.__wasm_bindgen_func_elem_13294(arg0, arg1, addBorrowedObject(arg2))') at https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-814356ab39c880e6.js:1410:44	22917@wasm-function[22917]\n22886@wasm-function[22886]\n20320@wasm-function[20320]\n3508@wasm-function[3508]\n8479@wasm-function[8479]\n22507@wasm-function[22507]\n16709@wasm-function[16709]\n14556@wasm-function[14556]\n9782@wasm-function[9782]\n@wasm-function[11110]\n@wasm-function[13959]\n1150@wasm-function[1150]\n13983@wasm-function[13983]\n__wasm_bindgen_func_elem_13294@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-814356ab39c880e6.js:1410:44\nreal@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-814356ab39c880e6.js:1627:21\ndispatchEvent@[native code]\nonTick@\nframe@https://woody-weed-bot-production-370f.up.railway.app/assets/game/skate.js:671:22	/garden	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-12 14:51:31.304988+00
20	unknown	d2985bc8501c69b253975455368871d1d59bb02c8dd7740d391a4bd3fe2c0a81	RuntimeError: Unreachable code should not be executed (evaluating 'wasm.__wasm_bindgen_func_elem_13294(arg0, arg1, addBorrowedObject(arg2))') at https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-814356ab39c880e6.js:1410:44	22917@wasm-function[22917]\n22886@wasm-function[22886]\n20320@wasm-function[20320]\n3508@wasm-function[3508]\n8479@wasm-function[8479]\n22507@wasm-function[22507]\n16709@wasm-function[16709]\n14556@wasm-function[14556]\n9782@wasm-function[9782]\n@wasm-function[11110]\n@wasm-function[13959]\n@wasm-function[1150]\n@wasm-function[13983]\n__wasm_bindgen_func_elem_13294@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-814356ab39c880e6.js:1410:44\nreal@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-814356ab39c880e6.js:1627:21\ndispatchEvent@[native code]\nonTick@\nframe@https://woody-weed-bot-production-370f.up.railway.app/assets/game/skate.js:671:22	/garden	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-12 14:51:31.342267+00
21	unknown	cef207d3bc9b475de55d26db719d2cb16a68867aad85ca393f87cdda2eee3bec	RuntimeError: Unreachable code should not be executed (evaluating 'wasm.__wasm_bindgen_func_elem_23331(retptr, arg0, arg1, addHeapObject(arg2))') at https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-f85d2932589aa547.js:1417:44	22812@wasm-function[22812]\n22781@wasm-function[22781]\n20225@wasm-function[20225]\n3494@wasm-function[3494]\n8438@wasm-function[8438]\n22403@wasm-function[22403]\n16630@wasm-function[16630]\n14486@wasm-function[14486]\n9733@wasm-function[9733]\n10789@wasm-function[10789]\n307@wasm-function[307]\n1872@wasm-function[1872]\n@wasm-function[594]\n@wasm-function[19936]\n@wasm-function[9355]\n@wasm-function[880]\n@wasm-function[1345]\n11119@wasm-function[11119]\n17180@wasm-function[17180]\n1110@wasm-function[1110]\n@wasm-function[1236]\n@wasm-function[1950]\n@wasm-function[10363]\n__wasm_bindgen_func_elem_23331@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-f85d2932589aa547.js:1417:44\nreal@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-f85d2932589aa547.js:1617:21	/garden	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-16 04:03:47.69826+00
22	unknown	c15c16669077add35e0c8d58db8598eabe3887fe1a885d4c56528b037042ff76	RuntimeError: Unreachable code should not be executed (evaluating 'wasm.__wasm_bindgen_func_elem_13030(arg0, arg1, addBorrowedObject(arg2))') at https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-8fdeb4666db133ad.js:1400:44	22581@wasm-function[22581]\n22550@wasm-function[22550]\n20022@wasm-function[20022]\n3462@wasm-function[3462]\n8351@wasm-function[8351]\n22175@wasm-function[22175]\n16461@wasm-function[16461]\n14345@wasm-function[14345]\n9638@wasm-function[9638]\n11848@wasm-function[11848]\n@wasm-function[3499]\n3261@wasm-function[3261]\n6841@wasm-function[6841]\n13780@wasm-function[13780]\n__wasm_bindgen_func_elem_13030@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-8fdeb4666db133ad.js:1400:44\nreal@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-8fdeb4666db133ad.js:1617:21\ndispatchEvent@[native code]\n@\n@https://telegram.org/js/telegram-web-app.js:435:21\ncallEventCallbacks@https://telegram.org/js/telegram-web-app.js:176:13\nreceiveWebViewEvent@https://telegram.org/js/telegram-web-app.js:434:31\nonBottomButtonPressed@https://telegram.org/js/telegram-web-app.js:1208:28\n@https://telegram.org/js/telegram-web-app.js:164:15\ncallEventCallbacks@https://telegram.org/js/telegram-web-app	/cart	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-18 12:38:24.880878+00
72	unknown	3828b0bb51a451e850c607898f069a96cc1fb4f1649086ddee1f28570d6d8d27	NotSupportedError: Failed to load because no supported source was found.	\N	/menu	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36	\N	2026-11-03 10:59:13.658382+00
79	unknown	6575abdfeb06760f6d0164629e24c28ba1d791b8434f6d4b0acc740e9a45d167	NotSupportedError: The operation is not supported.	\N	/menu	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-11-03 11:16:35.225625+00
23	unknown	c15c16669077add35e0c8d58db8598eabe3887fe1a885d4c56528b037042ff76	RuntimeError: Unreachable code should not be executed (evaluating 'wasm.__wasm_bindgen_func_elem_13030(arg0, arg1, addBorrowedObject(arg2))') at https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-8fdeb4666db133ad.js:1400:44	22581@wasm-function[22581]\n22550@wasm-function[22550]\n20022@wasm-function[20022]\n3462@wasm-function[3462]\n8351@wasm-function[8351]\n22175@wasm-function[22175]\n16461@wasm-function[16461]\n14345@wasm-function[14345]\n16165@wasm-function[16165]\n6841@wasm-function[6841]\n13780@wasm-function[13780]\n__wasm_bindgen_func_elem_13030@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-8fdeb4666db133ad.js:1400:44\nreal@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-8fdeb4666db133ad.js:1617:21\ndispatchEvent@[native code]\n@\n@https://telegram.org/js/telegram-web-app.js:435:21\ncallEventCallbacks@https://telegram.org/js/telegram-web-app.js:176:13\nreceiveWebViewEvent@https://telegram.org/js/telegram-web-app.js:434:31\nonBottomButtonPressed@https://telegram.org/js/telegram-web-app.js:1208:28\n@https://telegram.org/js/telegram-web-app.js:164:15\ncallEventCallbacks@https://telegram.org/js/telegram-web-app.js:176:13\nreceiveEvent@https://telegram.org/js/telegram-web-app.js:163	/cart	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-18 12:38:29.102399+00
24	unknown	c15c16669077add35e0c8d58db8598eabe3887fe1a885d4c56528b037042ff76	RuntimeError: Unreachable code should not be executed (evaluating 'wasm.__wasm_bindgen_func_elem_13030(arg0, arg1, addBorrowedObject(arg2))') at https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-8fdeb4666db133ad.js:1400:44	22581@wasm-function[22581]\n22550@wasm-function[22550]\n20022@wasm-function[20022]\n3462@wasm-function[3462]\n8351@wasm-function[8351]\n22175@wasm-function[22175]\n16461@wasm-function[16461]\n14345@wasm-function[14345]\n16165@wasm-function[16165]\n6841@wasm-function[6841]\n13780@wasm-function[13780]\n__wasm_bindgen_func_elem_13030@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-8fdeb4666db133ad.js:1400:44\nreal@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-8fdeb4666db133ad.js:1617:21\ndispatchEvent@[native code]\n@\n@https://telegram.org/js/telegram-web-app.js:435:21\ncallEventCallbacks@https://telegram.org/js/telegram-web-app.js:176:13\nreceiveWebViewEvent@https://telegram.org/js/telegram-web-app.js:434:31\nonBottomButtonPressed@https://telegram.org/js/telegram-web-app.js:1208:28\n@https://telegram.org/js/telegram-web-app.js:164:15\ncallEventCallbacks@https://telegram.org/js/telegram-web-app.js:176:13\nreceiveEvent@https://telegram.org/js/telegram-web-app.js:163	/cart	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-18 12:38:30.141117+00
25	unknown	c15c16669077add35e0c8d58db8598eabe3887fe1a885d4c56528b037042ff76	RuntimeError: Unreachable code should not be executed (evaluating 'wasm.__wasm_bindgen_func_elem_13030(arg0, arg1, addBorrowedObject(arg2))') at https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-8fdeb4666db133ad.js:1400:44	22581@wasm-function[22581]\n22550@wasm-function[22550]\n20022@wasm-function[20022]\n3462@wasm-function[3462]\n8351@wasm-function[8351]\n22175@wasm-function[22175]\n16461@wasm-function[16461]\n14345@wasm-function[14345]\n16165@wasm-function[16165]\n6841@wasm-function[6841]\n13780@wasm-function[13780]\n__wasm_bindgen_func_elem_13030@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-8fdeb4666db133ad.js:1400:44\nreal@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-8fdeb4666db133ad.js:1617:21\ndispatchEvent@[native code]\n@\n@https://telegram.org/js/telegram-web-app.js:435:21\ncallEventCallbacks@https://telegram.org/js/telegram-web-app.js:176:13\nreceiveWebViewEvent@https://telegram.org/js/telegram-web-app.js:434:31\nonBottomButtonPressed@https://telegram.org/js/telegram-web-app.js:1208:28\n@https://telegram.org/js/telegram-web-app.js:164:15\ncallEventCallbacks@https://telegram.org/js/telegram-web-app.js:176:13\nreceiveEvent@https://telegram.org/js/telegram-web-app.js:163	/cart	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-18 12:38:36.589545+00
26	unknown	c15c16669077add35e0c8d58db8598eabe3887fe1a885d4c56528b037042ff76	RuntimeError: Unreachable code should not be executed (evaluating 'wasm.__wasm_bindgen_func_elem_13030(arg0, arg1, addBorrowedObject(arg2))') at https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-8fdeb4666db133ad.js:1400:44	22581@wasm-function[22581]\n22550@wasm-function[22550]\n20022@wasm-function[20022]\n3462@wasm-function[3462]\n8351@wasm-function[8351]\n22175@wasm-function[22175]\n16461@wasm-function[16461]\n14345@wasm-function[14345]\n16165@wasm-function[16165]\n6841@wasm-function[6841]\n13780@wasm-function[13780]\n__wasm_bindgen_func_elem_13030@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-8fdeb4666db133ad.js:1400:44\nreal@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-8fdeb4666db133ad.js:1617:21\ndispatchEvent@[native code]\n@\n@https://telegram.org/js/telegram-web-app.js:435:21\ncallEventCallbacks@https://telegram.org/js/telegram-web-app.js:176:13\nreceiveWebViewEvent@https://telegram.org/js/telegram-web-app.js:434:31\nonBottomButtonPressed@https://telegram.org/js/telegram-web-app.js:1208:28\n@https://telegram.org/js/telegram-web-app.js:164:15\ncallEventCallbacks@https://telegram.org/js/telegram-web-app.js:176:13\nreceiveEvent@https://telegram.org/js/telegram-web-app.js:163	/cart	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-18 12:38:36.977653+00
27	unknown	c15c16669077add35e0c8d58db8598eabe3887fe1a885d4c56528b037042ff76	RuntimeError: Unreachable code should not be executed (evaluating 'wasm.__wasm_bindgen_func_elem_13030(arg0, arg1, addBorrowedObject(arg2))') at https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-8fdeb4666db133ad.js:1400:44	22581@wasm-function[22581]\n22550@wasm-function[22550]\n20022@wasm-function[20022]\n3462@wasm-function[3462]\n8351@wasm-function[8351]\n22175@wasm-function[22175]\n16461@wasm-function[16461]\n14345@wasm-function[14345]\n16165@wasm-function[16165]\n6841@wasm-function[6841]\n13780@wasm-function[13780]\n__wasm_bindgen_func_elem_13030@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-8fdeb4666db133ad.js:1400:44\nreal@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-8fdeb4666db133ad.js:1617:21\ndispatchEvent@[native code]\n@\n@https://telegram.org/js/telegram-web-app.js:435:21\ncallEventCallbacks@https://telegram.org/js/telegram-web-app.js:176:13\nreceiveWebViewEvent@https://telegram.org/js/telegram-web-app.js:434:31\nonBottomButtonPressed@https://telegram.org/js/telegram-web-app.js:1208:28\n@https://telegram.org/js/telegram-web-app.js:164:15\ncallEventCallbacks@https://telegram.org/js/telegram-web-app.js:176:13\nreceiveEvent@https://telegram.org/js/telegram-web-app.js:163	/cart	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-18 12:38:38.205418+00
71	unknown	3828b0bb51a451e850c607898f069a96cc1fb4f1649086ddee1f28570d6d8d27	NotSupportedError: Failed to load because no supported source was found.	\N	/menu	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36	\N	2026-11-03 10:59:13.658074+00
80	unknown	6575abdfeb06760f6d0164629e24c28ba1d791b8434f6d4b0acc740e9a45d167	NotSupportedError: The operation is not supported.	\N	/menu	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-11-03 11:16:35.719321+00
28	unknown	c15c16669077add35e0c8d58db8598eabe3887fe1a885d4c56528b037042ff76	RuntimeError: Unreachable code should not be executed (evaluating 'wasm.__wasm_bindgen_func_elem_13030(arg0, arg1, addBorrowedObject(arg2))') at https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-8fdeb4666db133ad.js:1400:44	22581@wasm-function[22581]\n22550@wasm-function[22550]\n20022@wasm-function[20022]\n3462@wasm-function[3462]\n8351@wasm-function[8351]\n22175@wasm-function[22175]\n16461@wasm-function[16461]\n14345@wasm-function[14345]\n16165@wasm-function[16165]\n6841@wasm-function[6841]\n13780@wasm-function[13780]\n__wasm_bindgen_func_elem_13030@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-8fdeb4666db133ad.js:1400:44\nreal@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-8fdeb4666db133ad.js:1617:21\ndispatchEvent@[native code]\n@\n@https://telegram.org/js/telegram-web-app.js:435:21\ncallEventCallbacks@https://telegram.org/js/telegram-web-app.js:176:13\nreceiveWebViewEvent@https://telegram.org/js/telegram-web-app.js:434:31\nonBottomButtonPressed@https://telegram.org/js/telegram-web-app.js:1208:28\n@https://telegram.org/js/telegram-web-app.js:164:15\ncallEventCallbacks@https://telegram.org/js/telegram-web-app.js:176:13\nreceiveEvent@https://telegram.org/js/telegram-web-app.js:163	/cart	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-18 12:38:38.386688+00
29	unknown	9f56ab17ba1176a9b4124235ec3b3479b0d558241a7dc967b66bc2ca6f946b83	RuntimeError: Unreachable code should not be executed (evaluating 'wasm.__wasm_bindgen_func_elem_13031(arg0, arg1, addBorrowedObject(arg2))') at https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-8d0af3137c6d722a.js:1403:44	22584@wasm-function[22584]\n22553@wasm-function[22553]\n20024@wasm-function[20024]\n3463@wasm-function[3463]\n8353@wasm-function[8353]\n22178@wasm-function[22178]\n16463@wasm-function[16463]\n14348@wasm-function[14348]\n9641@wasm-function[9641]\n11851@wasm-function[11851]\n@wasm-function[3500]\n3262@wasm-function[3262]\n4013@wasm-function[4013]\n13783@wasm-function[13783]\n__wasm_bindgen_func_elem_13031@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-8d0af3137c6d722a.js:1403:44\nreal@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-8d0af3137c6d722a.js:1620:21\ndispatchEvent@[native code]\n@\n@https://telegram.org/js/telegram-web-app.js:435:21\ncallEventCallbacks@https://telegram.org/js/telegram-web-app.js:176:13\nreceiveWebViewEvent@https://telegram.org/js/telegram-web-app.js:434:31\nonBottomButtonPressed@https://telegram.org/js/telegram-web-app.js:1208:28\n@https://telegram.org/js/telegram-web-app.js:164:15\ncallEventCallbacks@https://telegram.org/js/telegram-web-app	/cart	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-18 13:04:21.492886+00
30	unknown	77aac3811ac2a7bdc2ea354fb12e637a10e6cb231fee2852aca83900039da49e	PANIC: panicked at /Users/playra/.cargo/registry/src/index.crates.io-1949cf8c6b5b557f/dioxus-core-0.6.3/src/global_context.rs:82:70:\ncalled `Result::unwrap()` on an `Err` value: RuntimeError at /Users/playra/.cargo/registry/src/index.crates.io-1949cf8c6b5b557f/dioxus-core-0.6.3/src/global_context.rs:82:70	/Users/playra/.cargo/registry/src/index.crates.io-1949cf8c6b5b557f/dioxus-core-0.6.3/src/global_context.rs:82:70	/cart	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-18 13:04:21.511403+00
31	unknown	9f56ab17ba1176a9b4124235ec3b3479b0d558241a7dc967b66bc2ca6f946b83	RuntimeError: Unreachable code should not be executed (evaluating 'wasm.__wasm_bindgen_func_elem_13031(arg0, arg1, addBorrowedObject(arg2))') at https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-8d0af3137c6d722a.js:1403:44	22584@wasm-function[22584]\n22553@wasm-function[22553]\n20024@wasm-function[20024]\n3463@wasm-function[3463]\n8353@wasm-function[8353]\n@wasm-function[22178]\n16463@wasm-function[16463]\n14348@wasm-function[14348]\n9641@wasm-function[9641]\n11851@wasm-function[11851]\n@wasm-function[3500]\n3262@wasm-function[3262]\n4013@wasm-function[4013]\n13783@wasm-function[13783]\n__wasm_bindgen_func_elem_13031@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-8d0af3137c6d722a.js:1403:44\nreal@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-8d0af3137c6d722a.js:1620:21\ndispatchEvent@[native code]\n@\n@https://telegram.org/js/telegram-web-app.js:435:21\ncallEventCallbacks@https://telegram.org/js/telegram-web-app.js:176:13\nreceiveWebViewEvent@https://telegram.org/js/telegram-web-app.js:434:31\nonBottomButtonPressed@https://telegram.org/js/telegram-web-app.js:1208:28\n@https://telegram.org/js/telegram-web-app.js:164:15\ncallEventCallbacks@https://telegram.org/js/telegram-web-app.js:1	/cart	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko)	\N	2026-08-18 14:16:18.539389+00
32	unknown	77aac3811ac2a7bdc2ea354fb12e637a10e6cb231fee2852aca83900039da49e	PANIC: panicked at /Users/playra/.cargo/registry/src/index.crates.io-1949cf8c6b5b557f/dioxus-core-0.6.3/src/global_context.rs:82:70:\ncalled `Result::unwrap()` on an `Err` value: RuntimeError at /Users/playra/.cargo/registry/src/index.crates.io-1949cf8c6b5b557f/dioxus-core-0.6.3/src/global_context.rs:82:70	/Users/playra/.cargo/registry/src/index.crates.io-1949cf8c6b5b557f/dioxus-core-0.6.3/src/global_context.rs:82:70	/cart	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko)	\N	2026-08-18 14:16:18.541086+00
33	unknown	acb4a923f5901e52f48d50ae75dd699b39eaea37f10e210351549b5e1168618f	PANIC: panicked at src/ui/game/garden.rs:677:29:\ncalled `Result::unwrap()` on an `Err` value: AlreadyBorrowedMut(AlreadyBorrowedMutError) at src/ui/game/garden.rs:677:29	src/ui/game/garden.rs:677:29	/garden	Mozilla/5.0 (iPhone; CPU iPhone OS 16_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-20 04:29:57.830734+00
34	unknown	332d4daf5aae1e5391e5c084680ad09ec29c0aab6295b78c5eba6bc9eb3384d2	RuntimeError: Unreachable code should not be executed (evaluating 'wasm.__wasm_bindgen_func_elem_23215(retptr, arg0, arg1, addHeapObject(arg2))') at https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-5d98fb4fde036d3c.js:1420:44	<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\nwasm-stub@[native code]\n__wasm_bindgen_func_elem_23215@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-5d98fb4fde036d3c.js:1420:44\nreal@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-5d98fb4fde036d3c.js:1620:21	/garden	Mozilla/5.0 (iPhone; CPU iPhone OS 16_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-20 04:29:57.838894+00
73	unknown	3828b0bb51a451e850c607898f069a96cc1fb4f1649086ddee1f28570d6d8d27	NotSupportedError: Failed to load because no supported source was found.	\N	/menu	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36	\N	2026-11-03 10:59:13.664422+00
35	unknown	332d4daf5aae1e5391e5c084680ad09ec29c0aab6295b78c5eba6bc9eb3384d2	RuntimeError: Unreachable code should not be executed (evaluating 'wasm.__wasm_bindgen_func_elem_23215(retptr, arg0, arg1, addHeapObject(arg2))') at https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-5d98fb4fde036d3c.js:1420:44	22696@wasm-function[22696]\n22665@wasm-function[22665]\n20134@wasm-function[20134]\n3482@wasm-function[3482]\n8409@wasm-function[8409]\n22292@wasm-function[22292]\n16562@wasm-function[16562]\n14437@wasm-function[14437]\n9704@wasm-function[9704]\n10749@wasm-function[10749]\n308@wasm-function[308]\n1865@wasm-function[1865]\n@wasm-function[594]\n@wasm-function[19848]\n@wasm-function[9326]\n@wasm-function[881]\n@wasm-function[1340]\n@wasm-function[11080]\n@wasm-function[17112]\n@wasm-function[1107]\n@wasm-function[1230]\n@wasm-function[1943]\n@wasm-function[10326]\n__wasm_bindgen_func_elem_23215@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-5d98fb4fde036d3c.js:1420:44\nreal@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-5d98fb4fde036d3c.js:1620:21	/garden	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko)	\N	2026-08-23 04:28:41.773095+00
36	unknown	acb4a923f5901e52f48d50ae75dd699b39eaea37f10e210351549b5e1168618f	PANIC: panicked at src/ui/game/garden.rs:677:29:\ncalled `Result::unwrap()` on an `Err` value: AlreadyBorrowedMut(AlreadyBorrowedMutError) at src/ui/game/garden.rs:677:29	src/ui/game/garden.rs:677:29	/garden	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko)	\N	2026-08-23 04:28:41.790361+00
37	unknown	caa2106726f88c1bbc8e0d84e15d406f13170034e535c0aad0d8db47cc49a611	RuntimeError: Unreachable code should not be executed (evaluating 'wasm.__wasm_bindgen_func_elem_23215(retptr, arg0, arg1, addHeapObject(arg2))') at https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-ec9cf03030c89e0b.js:1420:44	22696@wasm-function[22696]\n22665@wasm-function[22665]\n20134@wasm-function[20134]\n@wasm-function[3482]\n8409@wasm-function[8409]\n@wasm-function[22292]\n16562@wasm-function[16562]\n14437@wasm-function[14437]\n9704@wasm-function[9704]\n10749@wasm-function[10749]\n@wasm-function[308]\n@wasm-function[1865]\n@wasm-function[594]\n@wasm-function[19848]\n@wasm-function[9326]\n@wasm-function[881]\n@wasm-function[1340]\n@wasm-function[11080]\n@wasm-function[17112]\n@wasm-function[1107]\n@wasm-function[1230]\n@wasm-function[1943]\n@wasm-function[10326]\n__wasm_bindgen_func_elem_23215@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-ec9cf03030c89e0b.js:1420:44\nreal@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-ec9cf03030c89e0b.js:1620:21	/garden	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-27 09:27:45.180415+00
38	unknown	acb4a923f5901e52f48d50ae75dd699b39eaea37f10e210351549b5e1168618f	PANIC: panicked at src/ui/game/garden.rs:677:29:\ncalled `Result::unwrap()` on an `Err` value: AlreadyBorrowedMut(AlreadyBorrowedMutError) at src/ui/game/garden.rs:677:29	src/ui/game/garden.rs:677:29	/garden	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-08-27 09:27:45.182895+00
39	unknown	acb4a923f5901e52f48d50ae75dd699b39eaea37f10e210351549b5e1168618f	PANIC: panicked at src/ui/game/garden.rs:677:29:\ncalled `Result::unwrap()` on an `Err` value: AlreadyBorrowedMut(AlreadyBorrowedMutError) at src/ui/game/garden.rs:677:29	src/ui/game/garden.rs:677:29	/garden	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko)	\N	2026-08-27 09:28:43.939105+00
40	unknown	caa2106726f88c1bbc8e0d84e15d406f13170034e535c0aad0d8db47cc49a611	RuntimeError: Unreachable code should not be executed (evaluating 'wasm.__wasm_bindgen_func_elem_23215(retptr, arg0, arg1, addHeapObject(arg2))') at https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-ec9cf03030c89e0b.js:1420:44	<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\n<?>.wasm-function[]@[wasm code]\nwasm-stub@[wasm code]\n__wasm_bindgen_func_elem_23215@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-ec9cf03030c89e0b.js:1420:44\nreal@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-ec9cf03030c89e0b.js:1620:21	/garden	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko)	\N	2026-08-27 09:28:43.942883+00
41	unknown	2d87154dcffeb609b880fc04b5440bd91d8d7f3fa99f8998cefed06e3e150397	RuntimeError: Unreachable code should not be executed (evaluating 'wasm.__wasm_bindgen_func_elem_12090(arg0, arg1, addBorrowedObject(arg2))') at https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-d421bc6b54b175c5.js:1411:44	22982@wasm-function[22982]\n22950@wasm-function[22950]\n20366@wasm-function[20366]\n3503@wasm-function[3503]\n8516@wasm-function[8516]\n22575@wasm-function[22575]\n16742@wasm-function[16742]\n14576@wasm-function[14576]\n9824@wasm-function[9824]\n11227@wasm-function[11227]\n13969@wasm-function[13969]\n3380@wasm-function[3380]\n6087@wasm-function[6087]\n1655@wasm-function[1655]\n13980@wasm-function[13980]\n__wasm_bindgen_func_elem_12090@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-d421bc6b54b175c5.js:1411:44\nreal@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-d421bc6b54b175c5.js:1620:21\ndispatchEvent@[native code]\nonTick@\nframe@https://woody-weed-bot-production-370f.up.railway.app/assets/game/skate.js:447:22	/garden	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-10-08 14:54:44.404455+00
42	unknown	ba5e95a053b5cd1fd9ff944fbe10b300407c9981e26c25109066d65665bfd94d	PANIC: panicked at src/ui/screens/skate_screen.rs:73:30:\ncalled `Result::unwrap()` on an `Err` value: Dropped(ValueDroppedError) at src/ui/screens/skate_screen.rs:73:30	src/ui/screens/skate_screen.rs:73:30	/garden	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-10-08 14:54:44.407612+00
74	unknown	3828b0bb51a451e850c607898f069a96cc1fb4f1649086ddee1f28570d6d8d27	NotSupportedError: Failed to load because no supported source was found.	\N	/menu	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36	\N	2026-11-03 10:59:13.666729+00
82	unknown	6575abdfeb06760f6d0164629e24c28ba1d791b8434f6d4b0acc740e9a45d167	NotSupportedError: The operation is not supported.	\N	/menu	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-11-03 11:16:35.790185+00
43	unknown	2d87154dcffeb609b880fc04b5440bd91d8d7f3fa99f8998cefed06e3e150397	RuntimeError: Unreachable code should not be executed (evaluating 'wasm.__wasm_bindgen_func_elem_12090(arg0, arg1, addBorrowedObject(arg2))') at https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-d421bc6b54b175c5.js:1411:44	22982@wasm-function[22982]\n22950@wasm-function[22950]\n20366@wasm-function[20366]\n3503@wasm-function[3503]\n8516@wasm-function[8516]\n22575@wasm-function[22575]\n16742@wasm-function[16742]\n14576@wasm-function[14576]\n9824@wasm-function[9824]\n@wasm-function[11227]\n@wasm-function[13969]\n3380@wasm-function[3380]\n6087@wasm-function[6087]\n1655@wasm-function[1655]\n13980@wasm-function[13980]\n__wasm_bindgen_func_elem_12090@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-d421bc6b54b175c5.js:1411:44\nreal@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-d421bc6b54b175c5.js:1620:21\ndispatchEvent@[native code]\nonTick@\nframe@https://woody-weed-bot-production-370f.up.railway.app/assets/game/skate.js:447:22	/garden	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-10-08 14:54:44.411464+00
44	unknown	ba5e95a053b5cd1fd9ff944fbe10b300407c9981e26c25109066d65665bfd94d	PANIC: panicked at src/ui/screens/skate_screen.rs:73:30:\ncalled `Result::unwrap()` on an `Err` value: Dropped(ValueDroppedError) at src/ui/screens/skate_screen.rs:73:30	src/ui/screens/skate_screen.rs:73:30	/garden	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-10-08 14:54:44.417511+00
45	unknown	2d87154dcffeb609b880fc04b5440bd91d8d7f3fa99f8998cefed06e3e150397	RuntimeError: Unreachable code should not be executed (evaluating 'wasm.__wasm_bindgen_func_elem_12090(arg0, arg1, addBorrowedObject(arg2))') at https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-d421bc6b54b175c5.js:1411:44	22982@wasm-function[22982]\n22950@wasm-function[22950]\n20366@wasm-function[20366]\n3503@wasm-function[3503]\n8516@wasm-function[8516]\n22575@wasm-function[22575]\n16742@wasm-function[16742]\n14576@wasm-function[14576]\n9824@wasm-function[9824]\n11227@wasm-function[11227]\n13969@wasm-function[13969]\n3380@wasm-function[3380]\n6087@wasm-function[6087]\n1655@wasm-function[1655]\n13980@wasm-function[13980]\n__wasm_bindgen_func_elem_12090@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-d421bc6b54b175c5.js:1411:44\nreal@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-d421bc6b54b175c5.js:1620:21\ndispatchEvent@[native code]\nonTick@\nframe@https://woody-weed-bot-production-370f.up.railway.app/assets/game/skate.js:447:22	/garden	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-10-08 14:54:44.417484+00
46	unknown	ba5e95a053b5cd1fd9ff944fbe10b300407c9981e26c25109066d65665bfd94d	PANIC: panicked at src/ui/screens/skate_screen.rs:73:30:\ncalled `Result::unwrap()` on an `Err` value: Dropped(ValueDroppedError) at src/ui/screens/skate_screen.rs:73:30	src/ui/screens/skate_screen.rs:73:30	/garden	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-10-08 14:54:44.418479+00
47	unknown	ba5e95a053b5cd1fd9ff944fbe10b300407c9981e26c25109066d65665bfd94d	PANIC: panicked at src/ui/screens/skate_screen.rs:73:30:\ncalled `Result::unwrap()` on an `Err` value: Dropped(ValueDroppedError) at src/ui/screens/skate_screen.rs:73:30	src/ui/screens/skate_screen.rs:73:30	/garden	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-10-08 14:54:44.44081+00
48	unknown	2d87154dcffeb609b880fc04b5440bd91d8d7f3fa99f8998cefed06e3e150397	RuntimeError: Unreachable code should not be executed (evaluating 'wasm.__wasm_bindgen_func_elem_12090(arg0, arg1, addBorrowedObject(arg2))') at https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-d421bc6b54b175c5.js:1411:44	22982@wasm-function[22982]\n22950@wasm-function[22950]\n20366@wasm-function[20366]\n3503@wasm-function[3503]\n8516@wasm-function[8516]\n22575@wasm-function[22575]\n16742@wasm-function[16742]\n14576@wasm-function[14576]\n9824@wasm-function[9824]\n@wasm-function[11227]\n@wasm-function[13969]\n3380@wasm-function[3380]\n6087@wasm-function[6087]\n1655@wasm-function[1655]\n13980@wasm-function[13980]\n__wasm_bindgen_func_elem_12090@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-d421bc6b54b175c5.js:1411:44\nreal@https://woody-weed-bot-production-370f.up.railway.app/woody-weed-bot-d421bc6b54b175c5.js:1620:21\ndispatchEvent@[native code]\nonTick@\nframe@https://woody-weed-bot-production-370f.up.railway.app/assets/game/skate.js:447:22	/garden	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-10-08 14:54:44.440818+00
76	unknown	3828b0bb51a451e850c607898f069a96cc1fb4f1649086ddee1f28570d6d8d27	NotSupportedError: Failed to load because no supported source was found.	\N	/menu	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36	\N	2026-11-03 10:59:13.886721+00
83	unknown	6575abdfeb06760f6d0164629e24c28ba1d791b8434f6d4b0acc740e9a45d167	NotSupportedError: The operation is not supported.	\N	/menu	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-11-03 11:16:35.796659+00
75	unknown	3828b0bb51a451e850c607898f069a96cc1fb4f1649086ddee1f28570d6d8d27	NotSupportedError: Failed to load because no supported source was found.	\N	/menu	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36	\N	2026-11-03 10:59:13.886761+00
77	unknown	6575abdfeb06760f6d0164629e24c28ba1d791b8434f6d4b0acc740e9a45d167	NotSupportedError: The operation is not supported.	\N	/menu	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-11-03 11:16:35.109644+00
81	unknown	6575abdfeb06760f6d0164629e24c28ba1d791b8434f6d4b0acc740e9a45d167	NotSupportedError: The operation is not supported.	\N	/menu	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-11-03 11:16:35.778853+00
49	unknown	3828b0bb51a451e850c607898f069a96cc1fb4f1649086ddee1f28570d6d8d27	NotSupportedError: Failed to load because no supported source was found.	\N	/menu	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36	\N	2026-11-03 10:46:55.535548+00
50	unknown	3828b0bb51a451e850c607898f069a96cc1fb4f1649086ddee1f28570d6d8d27	NotSupportedError: Failed to load because no supported source was found.	\N	/menu	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36	\N	2026-11-03 10:46:55.540324+00
51	unknown	3828b0bb51a451e850c607898f069a96cc1fb4f1649086ddee1f28570d6d8d27	NotSupportedError: Failed to load because no supported source was found.	\N	/menu	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36	\N	2026-11-03 10:46:55.542815+00
52	unknown	3828b0bb51a451e850c607898f069a96cc1fb4f1649086ddee1f28570d6d8d27	NotSupportedError: Failed to load because no supported source was found.	\N	/menu	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36	\N	2026-11-03 10:46:55.580096+00
53	unknown	3828b0bb51a451e850c607898f069a96cc1fb4f1649086ddee1f28570d6d8d27	NotSupportedError: Failed to load because no supported source was found.	\N	/menu	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36	\N	2026-11-03 10:46:55.580683+00
54	unknown	3828b0bb51a451e850c607898f069a96cc1fb4f1649086ddee1f28570d6d8d27	NotSupportedError: Failed to load because no supported source was found.	\N	/menu	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36	\N	2026-11-03 10:46:55.581151+00
55	unknown	3828b0bb51a451e850c607898f069a96cc1fb4f1649086ddee1f28570d6d8d27	NotSupportedError: Failed to load because no supported source was found.	\N	/menu	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36	\N	2026-11-03 10:46:55.633313+00
57	unknown	6575abdfeb06760f6d0164629e24c28ba1d791b8434f6d4b0acc740e9a45d167	NotSupportedError: The operation is not supported.	\N	/menu	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-11-03 10:48:40.610208+00
56	unknown	6575abdfeb06760f6d0164629e24c28ba1d791b8434f6d4b0acc740e9a45d167	NotSupportedError: The operation is not supported.	\N	/menu	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-11-03 10:48:40.610242+00
58	unknown	6575abdfeb06760f6d0164629e24c28ba1d791b8434f6d4b0acc740e9a45d167	NotSupportedError: The operation is not supported.	\N	/menu	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-11-03 10:48:40.612176+00
59	unknown	6575abdfeb06760f6d0164629e24c28ba1d791b8434f6d4b0acc740e9a45d167	NotSupportedError: The operation is not supported.	\N	/menu	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-11-03 10:48:40.617288+00
60	unknown	6575abdfeb06760f6d0164629e24c28ba1d791b8434f6d4b0acc740e9a45d167	NotSupportedError: The operation is not supported.	\N	/menu	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-11-03 10:48:40.617306+00
61	unknown	6575abdfeb06760f6d0164629e24c28ba1d791b8434f6d4b0acc740e9a45d167	NotSupportedError: The operation is not supported.	\N	/menu	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-11-03 10:48:40.623282+00
62	unknown	6575abdfeb06760f6d0164629e24c28ba1d791b8434f6d4b0acc740e9a45d167	NotSupportedError: The operation is not supported.	\N	/menu	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148	\N	2026-11-03 10:48:40.643226+00
63	unknown	3828b0bb51a451e850c607898f069a96cc1fb4f1649086ddee1f28570d6d8d27	NotSupportedError: Failed to load because no supported source was found.	\N	/menu	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36	\N	2026-11-03 10:52:25.927781+00
64	unknown	3828b0bb51a451e850c607898f069a96cc1fb4f1649086ddee1f28570d6d8d27	NotSupportedError: Failed to load because no supported source was found.	\N	/menu	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36	\N	2026-11-03 10:52:25.940821+00
65	unknown	3828b0bb51a451e850c607898f069a96cc1fb4f1649086ddee1f28570d6d8d27	NotSupportedError: Failed to load because no supported source was found.	\N	/menu	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36	\N	2026-11-03 10:52:25.942794+00
66	unknown	3828b0bb51a451e850c607898f069a96cc1fb4f1649086ddee1f28570d6d8d27	NotSupportedError: Failed to load because no supported source was found.	\N	/menu	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36	\N	2026-11-03 10:52:26.004867+00
67	unknown	3828b0bb51a451e850c607898f069a96cc1fb4f1649086ddee1f28570d6d8d27	NotSupportedError: Failed to load because no supported source was found.	\N	/menu	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36	\N	2026-11-03 10:52:26.004748+00
68	unknown	3828b0bb51a451e850c607898f069a96cc1fb4f1649086ddee1f28570d6d8d27	NotSupportedError: Failed to load because no supported source was found.	\N	/menu	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36	\N	2026-11-03 10:52:26.005954+00
69	unknown	3828b0bb51a451e850c607898f069a96cc1fb4f1649086ddee1f28570d6d8d27	NotSupportedError: Failed to load because no supported source was found.	\N	/menu	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36	\N	2026-11-03 10:52:26.007526+00
70	unknown	3828b0bb51a451e850c607898f069a96cc1fb4f1649086ddee1f28570d6d8d27	NotSupportedError: Failed to load because no supported source was found.	\N	/menu	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/155.0.0.0 Safari/537.36	\N	2026-11-03 10:59:13.652419+00
85	unknown	e65fab64a5db2584695d34762527bf906d917b8cb1dc7369f4d16f8554990b36	TypeError: undefined is not an object (evaluating 'window.TelegramGameProxy.receiveEvent') at https://good-time-agency-130-17-9-230.sslip.io/?wwb_v=179&v=9c8c911cfbb849cd#tgWebAppData=query_id%3DAAHom5UIAAAAAOiblQilQxZH%26user%3D%257B%2522id%2522%253A144022504%252C%2522first_name%2522%253A%2522Dmitrii%2522%252C%2522last_name%2522%253A%2522T27%2520DEV%2522%252C%2522username%2522%253A%2522t27_dev%2522%252C%2522language_code%2522%253A%2522ru%2522%252C%2522is_premium%2522%253Atrue%252C%2522allows_write_to_pm%2522%253Atrue%252C%2522photo_url%2522%253A%2522https%253A%255C%252F%255C%252Ft.me%255C%252Fi%255C%252Fuserpic%255C%252F320%255C%252FtR0QjJduOxMDGPYL3G5eItFtmnJq4LRa1WPzaQwiBbg.svg%2522%257D%26auth_date%3D1797403402%26signature%3D7Gm0QdZK5ZO9NuvDxoE2n7KmQDLypKE0Cbkbho3H3PtIWBHg3WYUp3zGPSiia20E9gc0hcV2oLhr2iwF59gHCQ%26hash%3D5c8e81d3691d3ea6b5ae51d800b45791ee1cd0af4ed07eafe1139319f6e910c5&tgWebAppVersion=9.6&tgWebAppPlatform=macos&tgWebAppThemeParams=%7B%22hint_color%22%3A%22%23b1c3d5%22%2C%22accent_text_color%22%3A%22%232ea6ff%22%2C%22bg_color%22%3A%22%2318222d%22%2C%22destructive_text_color%22%3A%22%23ef5b5b%22%2C%22header_bg_color%22%3A%22%23131415%22%2C%22button_text_color%22%3A%22%23ffffff%22%2C%22text_color%22%3A%22%23ffffff%22%2C%22subtitle_text_color%22%3A%22%23b1c3d5%22%2C%22link_color%22%3A%22%2362bcf9%22%2C%22section_separator_color%22%3A%22%23213040%22%2C%22button_color%22%3A%22%232ea6ff%22%2C%22secondary_bg_color%22%3A%22%23131415%22%2C%22section_bg_color%22%3A%22%2318222d%22%2C%22section_header_text_color%22%3A%22%23b1c3d5%22%2C%22bottom_bar_bg_color%22%3A%22%23213040%22%7D:1:110	global code@https://good-time-agency-130-17-9-230.sslip.io/:1:110	/	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko)	\N	2026-12-16 06:43:27.361548+00
84	unknown	e65fab64a5db2584695d34762527bf906d917b8cb1dc7369f4d16f8554990b36	TypeError: undefined is not an object (evaluating 'window.TelegramGameProxy.receiveEvent') at https://good-time-agency-130-17-9-230.sslip.io/?wwb_v=179&v=9c8c911cfbb849cd#tgWebAppData=query_id%3DAAHom5UIAAAAAOiblQilQxZH%26user%3D%257B%2522id%2522%253A144022504%252C%2522first_name%2522%253A%2522Dmitrii%2522%252C%2522last_name%2522%253A%2522T27%2520DEV%2522%252C%2522username%2522%253A%2522t27_dev%2522%252C%2522language_code%2522%253A%2522ru%2522%252C%2522is_premium%2522%253Atrue%252C%2522allows_write_to_pm%2522%253Atrue%252C%2522photo_url%2522%253A%2522https%253A%255C%252F%255C%252Ft.me%255C%252Fi%255C%252Fuserpic%255C%252F320%255C%252FtR0QjJduOxMDGPYL3G5eItFtmnJq4LRa1WPzaQwiBbg.svg%2522%257D%26auth_date%3D1797403402%26signature%3D7Gm0QdZK5ZO9NuvDxoE2n7KmQDLypKE0Cbkbho3H3PtIWBHg3WYUp3zGPSiia20E9gc0hcV2oLhr2iwF59gHCQ%26hash%3D5c8e81d3691d3ea6b5ae51d800b45791ee1cd0af4ed07eafe1139319f6e910c5&tgWebAppVersion=9.6&tgWebAppPlatform=macos&tgWebAppThemeParams=%7B%22hint_color%22%3A%22%23b1c3d5%22%2C%22accent_text_color%22%3A%22%232ea6ff%22%2C%22bg_color%22%3A%22%2318222d%22%2C%22destructive_text_color%22%3A%22%23ef5b5b%22%2C%22header_bg_color%22%3A%22%23131415%22%2C%22button_text_color%22%3A%22%23ffffff%22%2C%22text_color%22%3A%22%23ffffff%22%2C%22subtitle_text_color%22%3A%22%23b1c3d5%22%2C%22link_color%22%3A%22%2362bcf9%22%2C%22section_separator_color%22%3A%22%23213040%22%2C%22button_color%22%3A%22%232ea6ff%22%2C%22secondary_bg_color%22%3A%22%23131415%22%2C%22section_bg_color%22%3A%22%2318222d%22%2C%22section_header_text_color%22%3A%22%23b1c3d5%22%2C%22bottom_bar_bg_color%22%3A%22%23213040%22%7D:1:110	global code@https://good-time-agency-130-17-9-230.sslip.io/:1:110	/	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko)	\N	2026-12-16 06:43:27.354518+00
88	unknown	e65fab64a5db2584695d34762527bf906d917b8cb1dc7369f4d16f8554990b36	TypeError: undefined is not an object (evaluating 'window.TelegramGameProxy.receiveEvent') at https://good-time-agency-130-17-9-230.sslip.io/?wwb_v=179&v=9c8c911cfbb849cd#tgWebAppData=query_id%3DAAHom5UIAAAAAOiblQilQxZH%26user%3D%257B%2522id%2522%253A144022504%252C%2522first_name%2522%253A%2522Dmitrii%2522%252C%2522last_name%2522%253A%2522T27%2520DEV%2522%252C%2522username%2522%253A%2522t27_dev%2522%252C%2522language_code%2522%253A%2522ru%2522%252C%2522is_premium%2522%253Atrue%252C%2522allows_write_to_pm%2522%253Atrue%252C%2522photo_url%2522%253A%2522https%253A%255C%252F%255C%252Ft.me%255C%252Fi%255C%252Fuserpic%255C%252F320%255C%252FtR0QjJduOxMDGPYL3G5eItFtmnJq4LRa1WPzaQwiBbg.svg%2522%257D%26auth_date%3D1797403402%26signature%3D7Gm0QdZK5ZO9NuvDxoE2n7KmQDLypKE0Cbkbho3H3PtIWBHg3WYUp3zGPSiia20E9gc0hcV2oLhr2iwF59gHCQ%26hash%3D5c8e81d3691d3ea6b5ae51d800b45791ee1cd0af4ed07eafe1139319f6e910c5&tgWebAppVersion=9.6&tgWebAppPlatform=macos&tgWebAppThemeParams=%7B%22hint_color%22%3A%22%23b1c3d5%22%2C%22accent_text_color%22%3A%22%232ea6ff%22%2C%22bg_color%22%3A%22%2318222d%22%2C%22destructive_text_color%22%3A%22%23ef5b5b%22%2C%22header_bg_color%22%3A%22%23131415%22%2C%22button_text_color%22%3A%22%23ffffff%22%2C%22text_color%22%3A%22%23ffffff%22%2C%22subtitle_text_color%22%3A%22%23b1c3d5%22%2C%22link_color%22%3A%22%2362bcf9%22%2C%22section_separator_color%22%3A%22%23213040%22%2C%22button_color%22%3A%22%232ea6ff%22%2C%22secondary_bg_color%22%3A%22%23131415%22%2C%22section_bg_color%22%3A%22%2318222d%22%2C%22section_header_text_color%22%3A%22%23b1c3d5%22%2C%22bottom_bar_bg_color%22%3A%22%23213040%22%7D:1:110	global code@https://good-time-agency-130-17-9-230.sslip.io/:1:110	/	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko)	\N	2026-12-16 06:43:29.450014+00
86	unknown	e65fab64a5db2584695d34762527bf906d917b8cb1dc7369f4d16f8554990b36	TypeError: undefined is not an object (evaluating 'window.TelegramGameProxy.receiveEvent') at https://good-time-agency-130-17-9-230.sslip.io/?wwb_v=179&v=9c8c911cfbb849cd#tgWebAppData=query_id%3DAAHom5UIAAAAAOiblQilQxZH%26user%3D%257B%2522id%2522%253A144022504%252C%2522first_name%2522%253A%2522Dmitrii%2522%252C%2522last_name%2522%253A%2522T27%2520DEV%2522%252C%2522username%2522%253A%2522t27_dev%2522%252C%2522language_code%2522%253A%2522ru%2522%252C%2522is_premium%2522%253Atrue%252C%2522allows_write_to_pm%2522%253Atrue%252C%2522photo_url%2522%253A%2522https%253A%255C%252F%255C%252Ft.me%255C%252Fi%255C%252Fuserpic%255C%252F320%255C%252FtR0QjJduOxMDGPYL3G5eItFtmnJq4LRa1WPzaQwiBbg.svg%2522%257D%26auth_date%3D1797403402%26signature%3D7Gm0QdZK5ZO9NuvDxoE2n7KmQDLypKE0Cbkbho3H3PtIWBHg3WYUp3zGPSiia20E9gc0hcV2oLhr2iwF59gHCQ%26hash%3D5c8e81d3691d3ea6b5ae51d800b45791ee1cd0af4ed07eafe1139319f6e910c5&tgWebAppVersion=9.6&tgWebAppPlatform=macos&tgWebAppThemeParams=%7B%22hint_color%22%3A%22%23b1c3d5%22%2C%22accent_text_color%22%3A%22%232ea6ff%22%2C%22bg_color%22%3A%22%2318222d%22%2C%22destructive_text_color%22%3A%22%23ef5b5b%22%2C%22header_bg_color%22%3A%22%23131415%22%2C%22button_text_color%22%3A%22%23ffffff%22%2C%22text_color%22%3A%22%23ffffff%22%2C%22subtitle_text_color%22%3A%22%23b1c3d5%22%2C%22link_color%22%3A%22%2362bcf9%22%2C%22section_separator_color%22%3A%22%23213040%22%2C%22button_color%22%3A%22%232ea6ff%22%2C%22secondary_bg_color%22%3A%22%23131415%22%2C%22section_bg_color%22%3A%22%2318222d%22%2C%22section_header_text_color%22%3A%22%23b1c3d5%22%2C%22bottom_bar_bg_color%22%3A%22%23213040%22%7D:1:110	global code@https://good-time-agency-130-17-9-230.sslip.io/:1:110	/	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko)	\N	2026-12-16 06:43:27.366202+00
87	unknown	e65fab64a5db2584695d34762527bf906d917b8cb1dc7369f4d16f8554990b36	TypeError: undefined is not an object (evaluating 'window.TelegramGameProxy.receiveEvent') at https://good-time-agency-130-17-9-230.sslip.io/?wwb_v=179&v=9c8c911cfbb849cd#tgWebAppData=query_id%3DAAHom5UIAAAAAOiblQilQxZH%26user%3D%257B%2522id%2522%253A144022504%252C%2522first_name%2522%253A%2522Dmitrii%2522%252C%2522last_name%2522%253A%2522T27%2520DEV%2522%252C%2522username%2522%253A%2522t27_dev%2522%252C%2522language_code%2522%253A%2522ru%2522%252C%2522is_premium%2522%253Atrue%252C%2522allows_write_to_pm%2522%253Atrue%252C%2522photo_url%2522%253A%2522https%253A%255C%252F%255C%252Ft.me%255C%252Fi%255C%252Fuserpic%255C%252F320%255C%252FtR0QjJduOxMDGPYL3G5eItFtmnJq4LRa1WPzaQwiBbg.svg%2522%257D%26auth_date%3D1797403402%26signature%3D7Gm0QdZK5ZO9NuvDxoE2n7KmQDLypKE0Cbkbho3H3PtIWBHg3WYUp3zGPSiia20E9gc0hcV2oLhr2iwF59gHCQ%26hash%3D5c8e81d3691d3ea6b5ae51d800b45791ee1cd0af4ed07eafe1139319f6e910c5&tgWebAppVersion=9.6&tgWebAppPlatform=macos&tgWebAppThemeParams=%7B%22hint_color%22%3A%22%23b1c3d5%22%2C%22accent_text_color%22%3A%22%232ea6ff%22%2C%22bg_color%22%3A%22%2318222d%22%2C%22destructive_text_color%22%3A%22%23ef5b5b%22%2C%22header_bg_color%22%3A%22%23131415%22%2C%22button_text_color%22%3A%22%23ffffff%22%2C%22text_color%22%3A%22%23ffffff%22%2C%22subtitle_text_color%22%3A%22%23b1c3d5%22%2C%22link_color%22%3A%22%2362bcf9%22%2C%22section_separator_color%22%3A%22%23213040%22%2C%22button_color%22%3A%22%232ea6ff%22%2C%22secondary_bg_color%22%3A%22%23131415%22%2C%22section_bg_color%22%3A%22%2318222d%22%2C%22section_header_text_color%22%3A%22%23b1c3d5%22%2C%22bottom_bar_bg_color%22%3A%22%23213040%22%7D:1:110	global code@https://good-time-agency-130-17-9-230.sslip.io/:1:110	/	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko)	\N	2026-12-16 06:43:27.47175+00
\.


--
-- Data for Name: client_event_logs; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.client_event_logs (id, event, detail, url_path, telegram_id, occurred_at) FROM stdin;
318e932f-3783-4563-8a1e-c67358d692af	cart_deep_link_opened	cart__test	/	1	2026-08-07 17:59:04.577127+00
f4322f69-d7bf-42a7-8f18-8e5fbbbed086	garden_screen_opened	garden_tab	\N	\N	2026-08-07 23:12:49.583195+00
b42c7a19-bac8-4883-a9fb-fa5ed22e330b	reorder_clicked	home	\N	\N	2026-08-08 07:04:52.067889+00
7604d364-89d6-44d3-87a8-500ebf249fc2	cart_banner_shown	home	\N	\N	2026-08-08 07:04:52.073157+00
52672f83-27ca-486a-a627-30da61d9ec7e	garden_screen_opened	garden_tab	\N	\N	2026-08-08 07:05:16.345549+00
10515885-caf6-4a22-928e-09cd20b6eec1	garden_screen_opened	garden_tab	\N	\N	2026-08-08 13:45:58.117359+00
2a29720a-90a1-4ea8-871c-a3f969457e6d	garden_screen_opened	garden_tab	\N	\N	2026-08-08 13:50:17.398748+00
a3cbce89-3346-4b47-bbe1-68f492a02f02	garden_screen_opened	garden_tab	\N	\N	2026-08-08 13:50:57.939284+00
1f4ac602-4947-45d4-9cd2-7ceb061a66b0	garden_screen_opened	garden_tab	\N	\N	2026-08-08 13:51:32.675057+00
6a861d92-5415-4c2a-b30c-d95f6912c771	garden_screen_opened	garden_tab	\N	\N	2026-08-08 13:54:52.145173+00
617d76ba-4c79-4d02-91de-6f6c73235714	garden_screen_opened	garden_tab	\N	\N	2026-08-08 13:55:15.665168+00
c0ebe22e-41cc-409f-a8e4-22521a1127b6	garden_screen_opened	garden_tab	\N	\N	2026-08-08 13:55:30.497068+00
fcfc9dba-9a11-4cfa-a4fd-6a61ba631ff2	garden_screen_opened	garden_tab	\N	\N	2026-08-08 13:55:44.363706+00
de9e3f22-4614-4304-8dde-aa96c6a04439	garden_screen_opened	garden_tab	\N	\N	2026-08-08 14:02:44.798838+00
659471af-89eb-46fd-93f8-ebc331b3edc6	garden_screen_opened	garden_tab	\N	\N	2026-08-09 11:52:25.937766+00
237afa9b-d719-4102-9b6d-b9eacdafc9c7	garden_water_tapped		\N	\N	2026-08-09 11:52:29.703073+00
a11a8612-ac31-4bd0-8ecf-1a775f09af42	garden_screen_opened	garden_tab	\N	\N	2026-08-09 11:57:01.844781+00
8e2dd313-f30e-4f2e-8e3a-39591fe75549	checkout_started		\N	\N	2026-08-09 11:57:45.881484+00
73404765-b063-4aaf-b751-d3671506537e	unknown	home_viral	\N	\N	2026-08-09 11:58:12.382067+00
ad989632-8cb0-4df1-8269-4c399d442463	garden_screen_opened	garden_tab	\N	\N	2026-08-09 11:58:37.084688+00
240de0c9-95bd-4934-bd24-b4e156b80a9f	garden_screen_opened	garden_tab	\N	\N	2026-08-09 12:23:44.460277+00
ed4c8323-94fd-4de0-b9fe-1bab0b1c52f8	garden_screen_opened	garden_tab	\N	\N	2026-08-09 12:23:50.681797+00
99e0f315-7838-47ef-ad28-71e04443955d	checkout_started		\N	\N	2026-08-09 12:23:57.796783+00
3872c70d-9c6f-4caa-85f6-54b02e3b9b1a	garden_screen_opened	garden_tab	\N	\N	2026-08-09 12:26:49.91818+00
a9243606-c456-406d-91cd-04978013459e	checkout_started		\N	\N	2026-08-09 13:18:15.503842+00
6f47b713-ca52-4172-b25e-caddb9134564	garden_screen_opened	garden_tab	\N	\N	2026-08-09 13:46:30.824994+00
11dc8421-64a8-4889-983c-8c077616262e	garden_screen_opened	garden_tab	\N	\N	2026-08-09 13:47:57.779017+00
191a9699-2b31-4e59-abb2-46ab5d2d57f1	garden_screen_opened	garden_tab	\N	\N	2026-08-09 14:16:53.617984+00
b8854032-ee65-4f82-8500-0c42fe5b8784	garden_screen_opened	garden_tab	\N	\N	2026-08-09 14:24:15.700841+00
199b59cb-c392-4612-93a9-0e51f50b6a20	garden_screen_opened	garden_tab	\N	\N	2026-08-09 14:24:52.28209+00
07ae3efe-be29-48d7-be32-808df339136f	garden_screen_opened	garden_tab	\N	\N	2026-08-09 15:03:38.295035+00
49f62831-b1d5-476a-88bd-ab86851b7f8b	garden_screen_opened	garden_tab	\N	\N	2026-08-09 15:04:44.002112+00
6d4660f4-fec2-4113-a560-2d14c2953660	garden_screen_opened	garden_tab	\N	\N	2026-08-09 15:25:14.327545+00
ceb0d42e-2307-4aed-b570-491c019fc2ef	garden_screen_opened	garden_tab	\N	\N	2026-08-09 15:40:05.599243+00
e203d1ec-29bc-48a4-acb6-8f8f4730013e	garden_screen_opened	garden_tab	\N	\N	2026-08-09 19:06:27.202888+00
419ab058-4eda-4b78-a052-8a65344c78a0	garden_screen_opened	garden_tab	\N	\N	2026-08-10 02:09:10.67109+00
2f63c9c2-d4b1-4c16-965f-26c91c22c32b	garden_screen_opened	garden_tab	\N	\N	2026-08-10 05:28:00.528669+00
67f9c917-cf63-4d54-85a8-c0db37949606	checkout_started		\N	\N	2026-08-10 11:11:20.986674+00
f85f4632-6cda-4de6-a496-9aa1d703c559	checkout_started		\N	\N	2026-08-10 11:38:32.68699+00
2051d819-1ec2-4ae0-9dbc-2f737d318b55	checkout_started		\N	\N	2026-08-10 12:08:56.949185+00
b60dd65c-da9a-40da-9a6f-d2690feee68e	checkout_error	422	\N	\N	2026-08-10 12:31:29.03434+00
102d9ee7-3e39-46b8-83b4-a319b67b97e6	checkout_started		\N	\N	2026-08-10 12:31:40.656677+00
01de2415-44ce-4368-8c63-43283fac2e0d	checkout_error	422	\N	\N	2026-08-10 12:31:53.671997+00
e9f1bd73-6a23-4090-9855-ffe658cdaba7	checkout_started		\N	\N	2026-08-10 12:56:13.480051+00
825976f3-89a8-4c43-a97e-36a5ce5d5792	garden_screen_opened	garden_tab	\N	\N	2026-08-11 10:47:14.538997+00
48626e4d-2b08-4ef5-a567-0017c2d31a52	garden_water_tapped		\N	\N	2026-08-11 10:47:18.470546+00
3ab1da46-5e7d-40a7-9405-0bece9c428f0	garden_screen_opened	garden_tab	\N	\N	2026-08-11 10:47:45.309979+00
6136c27e-ad7d-4ce9-896b-e4de439eb01b	garden_screen_opened	garden_tab	\N	\N	2026-08-11 13:14:47.805027+00
653bae4c-60db-445a-8841-6a841f67aa04	garden_screen_opened	garden_tab	\N	\N	2026-08-11 14:52:28.132482+00
30557ed7-3a7f-40c6-a24c-72f9fa1b74e7	garden_screen_opened	garden_tab	\N	\N	2026-08-12 05:20:25.415201+00
801a22fc-a2e8-41ce-8a3c-020094ca77e6	garden_screen_opened	garden_tab	\N	\N	2026-08-12 06:10:25.951696+00
5b200e7b-a219-4a9a-82c8-7e8f6d95fa4a	garden_screen_opened	garden_tab	\N	\N	2026-08-12 07:42:05.191723+00
9e7a860a-9b11-4d9e-9d5f-9a094654096a	garden_screen_opened	garden_tab	\N	\N	2026-08-12 07:48:51.186662+00
7ce987cf-7567-4511-b20d-f70850cfa14f	garden_screen_opened	garden_tab	\N	\N	2026-08-12 08:40:57.892882+00
89e8958a-e0a9-40bf-859a-41afa53dbd41	garden_screen_opened	garden_tab	\N	\N	2026-08-12 09:42:56.266738+00
86968758-d065-435b-8fc3-096d12e23b1d	garden_screen_opened	garden_tab	\N	\N	2026-08-12 09:43:35.995968+00
3db692b1-dcdf-4018-ae4b-47f04fb0fe19	garden_screen_opened	garden_tab	\N	\N	2026-08-12 09:44:11.93071+00
34af6b5f-62fc-4f48-8f7a-567104de44d6	garden_water_tapped		\N	\N	2026-08-12 09:44:19.469054+00
3b8534d4-04eb-44af-80fd-b01f0b368e48	garden_screen_opened	garden_tab	\N	\N	2026-08-12 09:50:03.699025+00
879638c9-f590-4ade-9344-3b156777095b	garden_screen_opened	garden_tab	\N	\N	2026-08-12 12:49:13.949355+00
dda86f0b-9166-4a4b-9c25-16eefb6915f0	garden_screen_opened	garden_tab	\N	\N	2026-08-12 12:49:47.224424+00
55e7a0c8-803d-4f23-ae99-12b5d163ebb6	garden_screen_opened	garden_tab	\N	\N	2026-08-12 14:50:06.850193+00
6168c818-8a89-4953-b502-6c9512c6d28b	garden_water_tapped		\N	\N	2026-08-12 14:50:10.813044+00
e1110faa-cdb8-49b2-8af7-2fd29184de78	garden_screen_opened	garden_tab	\N	\N	2026-08-12 14:50:56.233536+00
15a9e438-b5aa-48f2-afbb-a4cc053f48eb	garden_screen_opened	garden_tab	\N	\N	2026-08-12 14:50:58.664507+00
03080e11-8831-4166-b097-95c086881d41	garden_screen_opened	garden_tab	\N	\N	2026-08-12 14:51:28.995631+00
07a35c31-1aa8-443c-9698-b9170da57030	garden_screen_opened	garden_tab	\N	\N	2026-08-12 15:53:57.3955+00
3a44036c-35ae-4fd1-ba43-ddaa6275425c	checkout_started		\N	\N	2026-08-12 17:07:12.469113+00
9e2d4367-cc61-46f0-bf18-ed0a7e553ac0	garden_screen_opened	garden_tab	\N	\N	2026-08-13 14:52:35.511772+00
afe4c738-cf41-4bca-9ceb-b81ba581bbe5	garden_water_tapped		\N	\N	2026-08-13 14:52:39.274788+00
7f3df3e0-9c1e-4c2f-b3a0-21abd87bc7dd	garden_screen_opened	garden_tab	\N	\N	2026-08-13 14:52:53.08874+00
90c4cd2a-75d3-4210-8632-da4c86ad48e6	garden_screen_opened	garden_tab	\N	\N	2026-08-13 15:44:46.078468+00
53f36b64-0e82-4872-8dab-a9f4bbb47312	garden_water_tapped		\N	\N	2026-08-13 15:44:49.55732+00
05c81017-895a-4a2a-8236-efe6fcc115bc	garden_screen_opened	garden_tab	\N	\N	2026-08-13 15:45:02.360256+00
cfc97429-1f45-4dc1-b972-dba7774cea3d	garden_screen_opened	garden_tab	\N	\N	2026-08-14 04:28:32.1028+00
d9d8176f-c28b-47f6-ba6d-8d41fd932ae2	garden_screen_opened	garden_tab	\N	\N	2026-08-14 04:32:43.874483+00
53c5271e-9f0c-4e69-ae96-2ad244bb064d	checkout_started		\N	\N	2026-08-14 13:17:04.801191+00
75c29f95-995e-46eb-8d73-718e5bc3081e	garden_screen_opened	garden_tab	\N	\N	2026-08-14 19:05:38.451221+00
f1ef82d6-d580-42e2-a230-540b621719ee	garden_water_tapped		\N	\N	2026-08-14 19:05:41.96183+00
e5b4789d-d555-4e89-a430-da3e315d61d7	garden_screen_opened	garden_tab	\N	\N	2026-08-14 21:01:42.350413+00
9f4e7ebe-30ec-4a96-a621-d0edf16ed317	garden_water_tapped		\N	\N	2026-08-14 21:01:51.7545+00
6e8be92d-1abc-41bd-acd4-34a03006fc07	garden_harvest_tapped		\N	\N	2026-08-14 21:01:56.888202+00
42f8019f-38da-4b95-8009-9d5b7b520df4	garden_screen_opened	garden_tab	\N	\N	2026-08-15 07:30:40.03526+00
626ad3d1-cfba-4429-b4e7-fe403b4ca215	garden_screen_opened	garden_tab	\N	\N	2026-08-16 04:03:42.695694+00
29560e97-8645-4f4c-ac79-32552e3204c9	garden_water_tapped		\N	\N	2026-08-16 04:03:47.58029+00
5f4244e5-104f-4098-9f3c-e30a242b7984	unknown		\N	\N	2026-08-18 04:09:11.235259+00
0291d376-5e00-4511-8093-ed49974c2836	garden_screen_opened	garden_tab	\N	\N	2026-08-18 04:09:13.629181+00
6cf48e3f-cbce-4a7f-9fba-ccdc4bf7bf6c	garden_water_tapped		\N	\N	2026-08-18 04:09:18.879656+00
5b00b9ff-a4de-4951-863f-21a0b1334e04	garden_screen_opened	garden_tab	\N	\N	2026-08-18 04:50:45.549915+00
08c79a76-5b4f-4662-ac12-f87bc58c7d44	garden_screen_opened	garden_tab	\N	\N	2026-08-18 05:12:31.833383+00
19f5bbd3-a986-4db0-a8ee-e1a911aed0be	garden_water_tapped		\N	\N	2026-08-18 05:12:45.523827+00
a8d7d437-8e96-4aa1-a0b5-1de3079f7680	garden_screen_opened	garden_tab	\N	\N	2026-08-18 05:12:59.953106+00
2212c8bb-7c41-4a29-892e-41d8cfb17589	garden_screen_opened	garden_tab	\N	\N	2026-08-18 05:32:22.357944+00
8a8f0f73-5e84-4f47-a92f-695714372765	garden_harvest_tapped		\N	\N	2026-08-18 05:32:26.125666+00
7f8e1878-964c-4b36-b91a-9580cf27a6f0	garden_screen_opened	garden_tab	\N	\N	2026-08-18 06:17:24.276752+00
c55c2b8d-ffd8-47b0-bdf7-2d59501c3924	garden_screen_opened	garden_tab	\N	\N	2026-08-18 07:35:09.028704+00
6fee378c-8591-46fa-a50b-0afa275ab45e	garden_screen_opened	garden_tab	\N	\N	2026-08-18 08:51:14.599641+00
927d1784-0bee-44f2-a231-924cc2efd838	cart_deep_link_opened		\N	\N	2026-08-18 10:01:48.621084+00
a0833c76-94fa-44f1-8af1-4f58632f0826	unknown		\N	\N	2026-08-18 10:03:12.848667+00
2b53cfc4-55b0-49e4-8f35-025e4f026323	unknown		\N	\N	2026-08-18 10:03:51.922492+00
29e1c52c-1311-4bfe-8ddc-61360eaa7c12	unknown		\N	\N	2026-08-18 10:05:04.79868+00
59fc5aba-77a5-40a5-b071-1026b259de38	unknown		\N	\N	2026-08-18 10:23:53.607922+00
dd981411-a8eb-4c77-88f3-facbfe4cce36	unknown		\N	\N	2026-08-18 11:08:04.911593+00
641c76d7-c924-488e-8935-4ef89d7beb16	garden_screen_opened	garden_tab	\N	\N	2026-08-18 11:09:07.819311+00
cdb71134-2caf-4b13-a3e4-c5f81e55980b	unknown		\N	\N	2026-08-18 11:09:58.293453+00
ac464ebb-ab65-4194-bf21-afc7936c4a9b	garden_screen_opened	garden_tab	\N	\N	2026-08-18 11:10:24.523177+00
d9ce0024-6b19-4fe6-b290-9e4ef5df2918	garden_screen_opened	garden_tab	\N	\N	2026-08-18 11:32:55.25683+00
b64080a7-0c36-4c7f-a05e-e84332e5fa59	garden_screen_opened	garden_tab	\N	\N	2026-08-18 11:44:02.210376+00
e43187f3-2670-47db-a679-5746ad18ed05	garden_screen_opened	garden_tab	\N	\N	2026-08-18 11:44:37.378044+00
c5d19e15-b167-4d35-a715-a28f7a1ba69d	unknown		\N	\N	2026-08-18 12:11:16.350331+00
369e407c-a3be-4fd1-8e47-da4a64dd657b	garden_screen_opened	garden_tab	\N	\N	2026-08-18 12:11:18.762414+00
5f7416f3-6526-4931-9e35-e2cdaaf5b4ba	garden_screen_opened	garden_tab	\N	\N	2026-08-18 12:17:19.925675+00
963216cd-ae3d-4f70-855e-85be612811cf	garden_screen_opened	garden_tab	\N	\N	2026-08-18 12:33:48.479006+00
d32f838a-5bb6-440c-8d51-ccf66df22c03	garden_screen_opened	garden_tab	\N	\N	2026-08-18 12:35:01.850832+00
d8f6f798-f1da-42a8-bd63-e9ec58489088	garden_screen_opened	garden_tab	\N	\N	2026-08-18 12:36:29.751743+00
a3d42db1-9c3a-467e-88f0-738e87e68af2	garden_screen_opened	garden_tab	\N	\N	2026-08-18 12:36:53.265278+00
dae95b53-dae1-4788-8d5e-721c36ec4b60	garden_screen_opened	garden_tab	\N	\N	2026-08-18 12:37:46.255213+00
3c97d239-2223-4460-86eb-65a701753112	garden_screen_opened	garden_tab	\N	\N	2026-08-18 12:38:05.097622+00
6d2ebf43-4954-4723-963b-994fbadc7fa8	cart_deep_link_opened		\N	\N	2026-08-18 12:41:00.333745+00
578b5ccf-035f-450a-976c-966dc07ec34b	garden_screen_opened	garden_tab	\N	\N	2026-08-18 13:04:14.263199+00
0bd8b533-e7f0-417d-a13c-b6d18bd2dda4	garden_screen_opened	garden_tab	\N	\N	2026-08-18 14:03:21.425852+00
2164a7c7-62f7-4c89-9f88-90be64cf19af	checkout_started		\N	\N	2026-08-18 14:37:58.320698+00
a722e1b2-3666-4918-9efe-3bb275bae201	garden_screen_opened	garden_tab	\N	\N	2026-08-18 15:11:50.16442+00
74af94a3-1537-4258-81ef-4073569ac89e	garden_screen_opened	garden_tab	\N	\N	2026-08-19 04:46:26.811422+00
fc252e4c-6a13-42fe-b4b1-843f5028f085	garden_screen_opened	garden_tab	\N	\N	2026-08-19 06:53:35.038005+00
278ec29d-1f8b-4d29-aaef-c2bdb468509e	garden_water_tapped		\N	\N	2026-08-19 06:53:43.44435+00
e406e4ab-54f6-4c16-b344-ee4b05a567fd	garden_screen_opened	garden_tab	\N	\N	2026-08-19 10:05:10.093608+00
6aaf7cdc-36b4-481d-a3eb-4631de001167	garden_screen_opened	garden_tab	\N	\N	2026-08-19 12:08:22.641889+00
e7c972f9-4086-4c0d-b939-9c53fccb5c93	garden_screen_opened	garden_tab	\N	\N	2026-08-19 12:09:25.184208+00
9ebcfc38-719b-41ae-ac45-f09409537343	garden_screen_opened	garden_tab	\N	\N	2026-08-19 14:46:06.744066+00
d459009e-882d-40bb-8785-f290b54764c7	garden_screen_opened	garden_tab	\N	\N	2026-08-19 18:05:56.643669+00
4df6aa24-73e6-4c17-99b5-88b2052bb889	unknown		\N	\N	2026-08-20 01:41:38.958315+00
4e95188b-99c2-46ce-a77a-0eb6d47336ee	garden_screen_opened	garden_tab	\N	\N	2026-08-20 01:41:39.089544+00
1654818c-0846-4f19-8784-c6beb356069a	garden_water_tapped		\N	\N	2026-08-20 01:41:45.536569+00
56d89002-abef-4225-9ca3-df598a0d01fd	garden_screen_opened	garden_tab	\N	\N	2026-08-20 04:10:00.507524+00
20fe23d4-76ef-48fe-834f-5c43a8ebf20a	garden_screen_opened	garden_tab	\N	\N	2026-08-20 04:28:12.73378+00
020d095c-3fca-46ff-99df-191eb5d86dfe	garden_water_tapped		\N	\N	2026-08-20 04:29:57.692259+00
a5e0b3c1-0ac8-4d4e-b344-6edf6e0249f7	garden_screen_opened	garden_tab	\N	\N	2026-08-20 04:30:05.605387+00
cb865816-49f5-4874-b02f-5e8a700f78fe	garden_screen_opened	garden_tab	\N	\N	2026-08-20 04:31:57.969915+00
05df028d-cd76-42e5-ab67-c55858c757cf	garden_screen_opened	garden_tab	\N	\N	2026-08-20 05:18:06.937378+00
cc5ae309-028e-4daa-9998-dd9767713d3b	garden_screen_opened	garden_tab	\N	\N	2026-08-20 09:16:47.13726+00
13fcaf46-82bc-4784-a9b4-5c7a72e67230	garden_screen_opened	garden_tab	\N	\N	2026-08-20 13:18:21.586952+00
05c19acb-56b5-4395-81cd-77dc8cff65d6	garden_water_tapped		\N	\N	2026-08-20 13:18:25.724887+00
b598e4d4-773b-4242-9a57-d1d8ae6aa811	garden_screen_opened	garden_tab	\N	\N	2026-08-20 17:12:00.381104+00
8f1abe11-6f82-43ca-bf33-a94c79c2bc32	garden_screen_opened	garden_tab	\N	\N	2026-08-20 19:45:03.876151+00
9f494731-fba9-4d42-9764-c985c5b2de2a	garden_screen_opened	garden_tab	\N	\N	2026-08-21 09:17:37.412429+00
382804fc-0bfd-4e92-84a7-59174a3bb86e	garden_water_tapped		\N	\N	2026-08-21 09:17:40.636039+00
49522dc3-757f-43c3-9e61-e91bd25d64db	garden_screen_opened	garden_tab	\N	\N	2026-08-21 09:18:22.639878+00
4c724e38-4546-4483-9bcb-9d6e87350b6f	garden_screen_opened	garden_tab	\N	\N	2026-08-21 15:03:57.973902+00
b655a4d6-2fd6-48b9-899f-598a5de50d38	checkout_started		\N	\N	2026-08-21 15:04:40.924253+00
0165a7bd-935f-4457-a159-7ca8bc49a628	checkout_started		\N	\N	2026-08-21 15:05:51.646258+00
04e771af-22b3-411c-b205-d4579612de29	garden_screen_opened	garden_tab	\N	\N	2026-08-22 10:17:37.792383+00
8b53c8c5-36cd-4def-94fa-da0f6b7f5072	garden_water_tapped		\N	\N	2026-08-22 10:17:43.20554+00
76e555cb-cb3c-47a0-a0df-116ba40af00e	garden_screen_opened	garden_tab	\N	\N	2026-08-22 14:40:20.845664+00
8b28a878-7a87-4894-bf6b-3bf3acb3ff2b	garden_screen_opened	garden_tab	\N	\N	2026-08-22 14:41:11.352738+00
3ef688cd-de20-4490-975d-cb8f5bb10e54	unknown		\N	\N	2026-08-23 04:28:31.291454+00
7f35d9cd-d954-4a98-beb6-ecb0f44c32ab	garden_screen_opened	garden_tab	\N	\N	2026-08-23 04:28:31.342908+00
7ed94f62-a2de-426d-b3a8-4b39f321d025	garden_water_tapped		\N	\N	2026-08-23 04:28:41.275076+00
3e0281b4-208c-4a62-a46d-32a487447200	garden_screen_opened	garden_tab	\N	\N	2026-08-23 05:33:54.821902+00
3550cc90-2c05-4b6f-a20f-247e940e8ba4	unknown		\N	\N	2026-08-23 06:12:51.637491+00
b800e04d-e285-4640-8f18-fe7707183240	garden_screen_opened	garden_tab	\N	\N	2026-08-23 06:12:51.914464+00
1d4b8df5-a2b9-4edf-89d9-20d287180e82	garden_screen_opened	garden_tab	\N	\N	2026-08-23 06:13:12.424697+00
696d7550-fedf-43cd-8393-8c3fc94614a1	garden_screen_opened	garden_tab	\N	\N	2026-08-23 09:16:26.491621+00
7a6cd12b-42c3-4080-8acc-e513fcaf6b5c	garden_screen_opened	garden_tab	\N	\N	2026-08-23 10:30:16.075193+00
14f50173-dd74-47ee-b39a-064772569a66	garden_water_tapped		\N	\N	2026-08-23 10:30:19.534528+00
0c092d86-f8ec-4fdd-bbac-294458e3fc24	unknown		\N	\N	2026-08-23 10:47:59.076053+00
db3c06a0-3dc7-4f7f-9cbb-11ceee7604b2	garden_screen_opened	garden_tab	\N	\N	2026-08-23 10:47:59.148677+00
c5dbd1a1-0af0-4be1-9231-17e814e25084	unknown	utm_b	\N	\N	2026-08-23 13:35:56.419998+00
61773a91-2fa2-4b94-96f4-6bf6693f525b	garden_screen_opened	garden_tab	\N	\N	2026-08-23 13:35:56.551173+00
ce626153-1f59-48cc-bb03-0412ec1fd8dd	garden_screen_opened	garden_tab	\N	\N	2026-08-23 15:26:23.730169+00
39683b8c-b565-4111-8ea3-a9e2a9f0668e	garden_screen_opened	garden_tab	\N	\N	2026-08-23 15:29:51.160104+00
63bf1edf-8583-4e8f-89f7-986d1c1823ad	garden_water_tapped		\N	\N	2026-08-23 15:30:05.470778+00
b71801da-5adc-449b-9438-1182a4d7d75f	unknown		\N	\N	2026-08-23 15:41:20.127784+00
b23eb681-f34e-4ddb-bd88-b8c07fdfcc5f	garden_screen_opened	garden_tab	\N	\N	2026-08-23 15:41:20.297278+00
8853d812-248b-4754-968c-a2d3b14103c9	garden_screen_opened	garden_tab	\N	\N	2026-08-23 16:23:15.335524+00
e1359058-9563-4815-b8c0-bfd58838de6e	unknown		\N	\N	2026-08-24 06:45:39.129227+00
61e71412-08e1-4608-950c-34fa7555a6ac	garden_screen_opened	garden_tab	\N	\N	2026-08-24 06:45:39.274667+00
59cfe682-6304-45a1-9250-4e247f6c0bcf	unknown	promo_event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	\N	\N	2026-08-24 08:36:43.841149+00
069c0416-4ea5-464f-93bc-c74eb026eead	unknown	promo_event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	\N	\N	2026-08-24 08:37:26.000453+00
fdf8bbc2-28b5-446b-879c-5b4051d291fb	garden_screen_opened	garden_tab	\N	\N	2026-08-24 12:11:56.942676+00
227fec92-9af6-49cf-8cf9-7967a0bd1dc6	garden_water_tapped		\N	\N	2026-08-24 12:11:59.928803+00
d9ddaaac-44d2-401a-b19e-9c19afa6c803	garden_screen_opened	garden_tab	\N	\N	2026-08-24 13:05:35.249518+00
79f0f3ca-c448-422a-8d5f-fbd798e03d4b	garden_screen_opened	garden_tab	\N	\N	2026-08-24 15:50:54.683294+00
2c725e0c-5c45-4fc3-9507-4d66ef1068d7	unknown		\N	\N	2026-08-24 16:23:24.286652+00
c6ac97c9-96be-4b52-a336-c6d0fbe36762	garden_screen_opened	garden_tab	\N	\N	2026-08-24 16:23:24.493285+00
98371df5-81de-421d-b93b-879f090efe96	garden_water_tapped		\N	\N	2026-08-24 16:23:27.638611+00
6f0e72e3-b750-481e-906a-c35e384a332a	garden_screen_opened	garden_tab	\N	\N	2026-08-25 09:47:57.662087+00
234137ca-f076-4e24-ac0e-d3e2b4b5c51a	garden_screen_opened	garden_tab	\N	\N	2026-08-25 09:55:09.562856+00
521cbc4c-2e9f-47bf-bbd8-2f04e81441cc	garden_screen_opened	garden_tab	\N	\N	2026-08-25 09:57:18.057543+00
fa9f03a1-3e77-4c8a-8632-1058eefcfdd1	garden_water_tapped		\N	\N	2026-08-25 09:57:31.263946+00
48902939-dce1-4bad-bfe5-3e946886253e	garden_screen_opened	garden_tab	\N	\N	2026-08-25 13:02:39.64836+00
5c21d2bc-db0d-490e-9aaa-e1ac16cc6d21	garden_water_tapped		\N	\N	2026-08-25 13:02:42.744073+00
22a9e9b5-08df-402c-a17e-2ce7172547c6	garden_screen_opened	garden_tab	\N	\N	2026-08-25 13:02:50.959085+00
02eabd11-0fb7-4419-9818-4240e2c14f7d	garden_screen_opened	garden_tab	\N	\N	2026-08-25 13:36:04.595024+00
f02c30f1-38f4-4cb3-91f2-380fed029e1e	garden_screen_opened	garden_tab	\N	\N	2026-08-25 13:36:39.425098+00
bf2e2ccc-2649-4f8a-943d-40451df2898a	garden_screen_opened	garden_tab	\N	\N	2026-08-25 15:58:02.913067+00
35c8540e-b3df-4236-a143-7e11b6fadf5e	garden_screen_opened	garden_tab	\N	\N	2026-08-25 17:21:14.472892+00
c84911a0-53d0-40c9-a553-b05496c1ba0f	garden_screen_opened	garden_tab	\N	\N	2026-08-25 17:56:40.322344+00
b3f4ceed-2df0-49ae-9615-a766b615cfae	garden_water_tapped		\N	\N	2026-08-25 17:57:10.504719+00
1ab1f990-0bbb-4698-bd82-0a9811894106	garden_screen_opened	garden_tab	\N	\N	2026-08-26 09:30:45.450002+00
db9b6c78-dd9e-4b46-af79-37f9b7b4c9dc	garden_water_tapped		\N	\N	2026-08-26 09:31:00.47063+00
7448ca5a-06df-48c7-b71b-08a3f570705b	garden_screen_opened	garden_tab	\N	\N	2026-08-26 09:48:44.141303+00
f4af99bf-91c3-4e5f-b800-7d38c8a77ca0	garden_screen_opened	garden_tab	\N	\N	2026-08-27 07:28:17.590435+00
eabad09c-8cb7-4f4d-ac28-407389579c48	garden_screen_opened	garden_tab	\N	\N	2026-08-27 09:27:35.162351+00
0315d76c-906c-4301-adb7-f782ff472b6f	garden_water_tapped		\N	\N	2026-08-27 09:27:44.656989+00
8568c6d8-dd57-456b-b2df-ece22400f747	garden_screen_opened	garden_tab	\N	\N	2026-08-27 09:28:04.529939+00
fa87d5e4-cb3e-46ba-8504-7e9159a37d4c	garden_screen_opened	garden_tab	\N	\N	2026-08-27 09:28:31.018698+00
ef11ce71-6740-4186-8e29-a1f568868578	garden_screen_opened	garden_tab	\N	\N	2026-08-27 09:28:39.305187+00
9ffdd115-a139-4807-a52f-b367f1400c69	garden_water_tapped		\N	\N	2026-08-27 09:28:43.283881+00
ab9faa04-80b3-4011-a77a-06b243aadc2d	unknown		\N	\N	2026-08-27 09:28:53.315346+00
e1b0c7ce-4120-48bc-835d-871d8e6063e7	garden_screen_opened	garden_tab	\N	\N	2026-08-27 09:28:53.489413+00
919f66d9-5765-4ee6-a594-0cad061ce629	garden_screen_opened	garden_tab	\N	\N	2026-08-27 10:44:50.7352+00
bf275c52-18ad-4291-8887-583658672e9f	garden_screen_opened	garden_tab	\N	\N	2026-08-27 10:45:24.518306+00
5bfb5949-9905-4b71-844c-e1d141d7aad3	garden_screen_opened	garden_tab	\N	\N	2026-08-27 17:02:41.582407+00
c1ab1c84-6d5b-491b-9572-1d55efa61a53	garden_screen_opened	garden_tab	\N	\N	2026-08-27 17:12:46.092375+00
7da00882-4354-4bff-8e1d-d7783f226d46	garden_screen_opened	garden_tab	\N	\N	2026-08-27 19:29:31.575885+00
2c8bf351-4722-44de-902d-a2e1a68c1e1e	garden_screen_opened	garden_tab	\N	\N	2026-08-28 04:01:37.299895+00
ec30629b-8f71-4cb8-afa6-41446294c4d4	garden_water_tapped		\N	\N	2026-08-28 04:01:45.382921+00
f8e2aee3-4b5a-450b-b730-5b0438c945ee	garden_screen_opened	garden_tab	\N	\N	2026-08-28 08:07:56.696121+00
e16b2232-093e-4660-9e0b-6c8f8ae0b8db	garden_screen_opened	garden_tab	\N	\N	2026-08-28 10:00:45.154119+00
6dc8efc7-f7d9-4b30-83f5-877c9a314e79	garden_water_tapped		\N	\N	2026-08-28 10:00:57.13072+00
3bc6c30d-d6dc-4b85-a8c1-5671fae24582	unknown		\N	\N	2026-08-29 05:10:00.265372+00
426eba76-714b-4550-a0a5-84f6385330bc	garden_screen_opened	garden_tab	\N	\N	2026-08-29 05:10:01.481334+00
4d9ebca4-d9a4-4572-866d-014b03d58595	garden_water_tapped		\N	\N	2026-08-29 05:10:14.299958+00
c5ec5c13-72b1-47a5-985d-0d9ba0cb712f	garden_screen_opened	garden_tab	\N	\N	2026-08-29 05:11:46.390137+00
35936616-1232-45eb-8136-c26c948a8afb	unknown		\N	\N	2026-08-29 05:11:46.395131+00
36376cb6-94bb-447a-a0d1-21aad27b6e74	garden_screen_opened	garden_tab	\N	\N	2026-08-29 13:17:43.947223+00
9fb880cc-d3d1-4cf1-b2e8-3e9fc43ccc8d	unknown		\N	\N	2026-08-29 16:00:44.044803+00
4912d8bc-7c66-4c21-9096-61fe444bc9e0	garden_screen_opened	garden_tab	\N	\N	2026-08-29 16:00:45.147369+00
2447ed0c-bea7-4d2b-926f-665f90957df5	garden_water_tapped		\N	\N	2026-08-29 16:00:53.718099+00
9f6bbbff-96e9-429f-9b99-3a780915729b	unknown		\N	\N	2026-08-30 08:04:34.265902+00
1b936ea2-a416-445f-a31e-5d6b6633f625	garden_screen_opened	garden_tab	\N	\N	2026-08-30 08:04:35.423339+00
7de891ce-415f-4893-9f8b-f4957b985164	garden_water_tapped		\N	\N	2026-08-30 08:04:49.862058+00
42c8e797-b566-484f-ba79-9f20824a9176	garden_screen_opened	garden_tab	\N	\N	2026-08-30 10:11:28.588703+00
82383b8c-3a35-4cca-beed-e4c14d78399c	garden_water_tapped		\N	\N	2026-08-30 10:11:42.462259+00
497a50fb-182c-430d-b418-1ed409cd5507	garden_screen_opened	garden_tab	\N	\N	2026-08-31 09:19:41.909773+00
39590729-adc1-42c6-9180-fc67e0065d23	unknown		\N	\N	2026-08-31 14:00:38.770356+00
404bd8f2-5243-498e-9547-8c62f0aef140	garden_screen_opened	garden_tab	\N	\N	2026-08-31 14:00:39.800224+00
a268227a-8dad-4bfb-8397-75b7d5790e6d	garden_water_tapped		\N	\N	2026-08-31 14:00:55.645377+00
fa32bb94-30bb-4d25-90f5-62405060fe00	unknown	promo_event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	\N	\N	2026-08-31 15:24:53.330509+00
4c90ed4e-33ff-416c-a6cd-a27cbc7d7358	garden_screen_opened	garden_tab	\N	\N	2026-08-31 17:10:02.499185+00
efe74aef-6800-4f67-b3c6-37b6215d21da	garden_water_tapped		\N	\N	2026-08-31 17:10:30.055234+00
e627789d-54a4-454c-8b9e-34edfdcaaa88	unknown		\N	\N	2026-08-31 17:59:19.341508+00
aaafecae-63f9-4c0d-9364-c96b0f6de352	garden_screen_opened	garden_tab	\N	\N	2026-08-31 17:59:20.47987+00
168ed599-a0f6-42a3-95ed-f6a2e20d199a	garden_screen_opened	garden_tab	\N	\N	2026-08-31 18:00:34.346649+00
58aec643-4b3b-4964-8f09-b685e267ff6f	garden_screen_opened	garden_tab	\N	\N	2026-08-31 21:41:17.39543+00
f2289cc8-598f-44fb-bf2a-3d6d7f8f8594	unknown		\N	\N	2026-09-01 04:20:44.55944+00
48695210-6d64-414a-8de4-75a2698b74ce	garden_screen_opened	garden_tab	\N	\N	2026-09-01 04:20:45.655098+00
783fe2d2-749a-4f65-82e2-4531b4eb3765	garden_water_tapped		\N	\N	2026-09-01 04:20:55.123298+00
3ad91973-29d3-42e4-93d8-8ae9e6d75d54	unknown		\N	\N	2026-09-01 04:46:06.738147+00
0d4376c7-a65a-4faa-982b-192f3179b297	garden_screen_opened	garden_tab	\N	\N	2026-09-01 04:46:08.048951+00
9cd18ed2-2832-4f17-9573-c94abafb2672	garden_water_tapped		\N	\N	2026-09-01 04:46:18.992502+00
8b5f1221-77ea-46ea-8502-706bfd9949dd	garden_screen_opened	garden_tab	\N	\N	2026-09-02 01:00:20.53703+00
81bc090b-2c02-4c64-a2e6-2c94df6ff84e	garden_water_tapped		\N	\N	2026-09-02 01:00:41.335092+00
6aca092e-f507-4315-83a8-daf3b7a40929	garden_screen_opened	garden_tab	\N	\N	2026-09-02 10:00:34.988346+00
c73e225e-754e-407b-930b-65bdbc65fb6b	garden_water_tapped		\N	\N	2026-09-02 10:00:44.869463+00
888177ec-9d43-4a4f-ad1a-9d7958a95b63	unknown	promo_event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	\N	\N	2026-09-02 17:39:15.700363+00
8946d41d-01bb-45c7-a60a-9150db60bad1	garden_screen_opened	garden_tab	\N	\N	2026-09-03 04:25:11.621722+00
ff66baa8-7ab9-4406-9de9-3d8e82b3802f	garden_screen_opened	garden_tab	\N	\N	2026-09-03 04:25:33.045894+00
e2f2af4f-9bf6-47dd-bc2e-3bbd6b761d82	garden_screen_opened	garden_tab	\N	\N	2026-09-03 07:42:30.91827+00
02795c49-ba61-4e12-b222-777c4bb01ccd	garden_water_tapped		\N	\N	2026-09-03 07:42:42.34938+00
543b2d61-5880-40a4-affa-88c223163bdb	garden_screen_opened	garden_tab	\N	\N	2026-09-03 10:22:55.367591+00
651907bd-2ea9-4768-99b8-97be0d1028bd	garden_water_tapped		\N	\N	2026-09-03 10:23:03.950282+00
0eb61dcd-db80-42b2-8f3f-ccfef510af49	unknown		\N	\N	2026-09-03 12:08:31.080396+00
2c7ac7a4-133b-49f8-9101-041c1eee0e46	garden_screen_opened	garden_tab	\N	\N	2026-09-03 12:08:32.177805+00
ac13daa4-31a5-4f03-bc38-8a5210b523cb	garden_water_tapped		\N	\N	2026-09-03 12:08:42.507443+00
33f1e631-ffc6-46e5-ace5-de4025af6744	garden_screen_opened	garden_tab	\N	\N	2026-09-03 14:29:15.168803+00
72928414-8a3e-4b21-8960-6998d7c21085	garden_screen_opened	garden_tab	\N	\N	2026-09-03 14:29:27.958734+00
89a18e1d-b2d2-42e1-adff-e97c696a5192	unknown	promo_event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	\N	\N	2026-09-04 04:46:26.405591+00
e4a9375b-0299-4ce5-bfa9-f76e4e414029	unknown		\N	\N	2026-09-04 10:11:14.867167+00
36892948-42c9-4926-aa9a-7bbad6edd2fa	garden_screen_opened	garden_tab	\N	\N	2026-09-04 10:11:15.003926+00
25cc8db0-250b-4eba-906e-9ab8c07dab1c	unknown		\N	\N	2026-09-04 18:52:41.028564+00
83148508-d1c7-45c2-be3b-b94223b6f153	garden_screen_opened	garden_tab	\N	\N	2026-09-04 18:52:42.068072+00
5cab4dd8-95ca-44e6-a2b5-9afb2d5bff61	garden_water_tapped		\N	\N	2026-09-04 18:52:52.116289+00
8daa82c2-96ad-425f-bad7-0a9e4714e7c3	garden_harvest_tapped		\N	\N	2026-09-04 18:52:58.988718+00
1ad84f44-8bd0-47bd-8f1f-cb9961e88546	garden_screen_opened	garden_tab	\N	\N	2026-09-05 06:01:48.756945+00
e979e94b-0f81-4bab-ab42-fbcb42e925c1	garden_water_tapped		\N	\N	2026-09-05 06:02:01.083844+00
5d029afe-9558-4ef4-85f9-098725773662	garden_screen_opened	garden_tab	\N	\N	2026-09-05 09:17:22.433774+00
c3dec8b4-9e83-4841-a4cd-ca44f435038b	garden_screen_opened	garden_tab	\N	\N	2026-09-06 13:28:52.487711+00
e4e17e9e-fbff-463c-8c3b-7fc0d65b5b83	garden_water_tapped		\N	\N	2026-09-06 13:29:12.920786+00
adf0578a-46c1-413e-9733-a07850204f22	unknown		\N	\N	2026-09-07 02:47:00.068578+00
ca272a4c-0024-4eca-8345-dd31540578e6	garden_screen_opened	garden_tab	\N	\N	2026-09-07 02:47:51.924089+00
1d1d5233-1762-43b9-a210-41416b670688	garden_water_tapped		\N	\N	2026-09-07 02:48:06.736533+00
463403e4-affb-4c4e-a832-908cb6aa1598	garden_screen_opened	garden_tab	\N	\N	2026-09-07 17:18:43.093072+00
063d569b-c347-4ac9-b808-202667b6d93a	garden_water_tapped		\N	\N	2026-09-07 17:18:52.00788+00
64c6813a-f7eb-421a-80a0-3e1a28b857b4	garden_screen_opened	garden_tab	\N	\N	2026-09-08 07:21:56.821169+00
d5a12a48-712a-4e4f-a900-bf80f985cc22	garden_water_tapped		\N	\N	2026-09-08 07:22:08.847678+00
8d70ec35-0f3a-42c3-929a-6ab7bf27b254	garden_screen_opened	garden_tab	\N	\N	2026-09-08 19:03:35.486006+00
39d1f47d-fc9d-4e3e-92c7-7df5fa222ce4	garden_water_tapped		\N	\N	2026-09-08 19:03:44.086009+00
cff76855-36e8-476b-8149-3b0153abf4a7	unknown		\N	\N	2026-09-08 19:12:38.014041+00
70b352d0-3860-402a-b8cf-89fb1bab97a1	garden_screen_opened	garden_tab	\N	\N	2026-09-08 19:12:38.157945+00
ee658fc6-45e6-4ee7-817e-f13c4ef6da4a	garden_water_tapped		\N	\N	2026-09-08 19:13:03.371899+00
979b5b34-b14b-4732-b263-960f15388c6e	garden_screen_opened	garden_tab	\N	\N	2026-09-09 11:54:30.577356+00
d09373ca-ace1-4465-87c5-4da8f57073c3	garden_screen_opened	garden_tab	\N	\N	2026-09-09 12:02:17.612644+00
d051269b-767e-414a-8d1b-581c2b42dcd2	unknown	promo_event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	\N	\N	2026-09-10 03:28:34.821092+00
0addebc4-fe66-4715-89c7-322ebc5c3751	unknown		\N	\N	2026-09-10 04:23:37.180786+00
eb8bab78-116d-4fbc-9a5b-0fb325bd92b7	garden_screen_opened	garden_tab	\N	\N	2026-09-10 04:23:38.271566+00
549693da-135a-4d51-8a85-0d1ec15df267	garden_water_tapped		\N	\N	2026-09-10 04:23:50.577895+00
fa9eda42-ff09-4bfe-a0da-bd188ca5ba3f	garden_screen_opened	garden_tab	\N	\N	2026-09-10 12:48:22.02288+00
9917322e-e198-4003-925e-e59edf2a089b	garden_water_tapped		\N	\N	2026-09-10 12:48:31.34172+00
732151a7-bbe2-4572-830c-ac4edb1e4734	garden_screen_opened	garden_tab	\N	\N	2026-09-11 06:48:52.775798+00
89399e3f-d921-4cbd-a3c8-7eae5220ad74	garden_water_tapped		\N	\N	2026-09-11 06:49:04.413528+00
eb1fce4c-c6e4-45a5-af34-11c8ab75fbd9	garden_screen_opened	garden_tab	\N	\N	2026-09-11 08:40:44.408744+00
80746444-d24a-4d47-8f34-f05ac53264dd	garden_water_tapped		\N	\N	2026-09-11 08:41:08.128259+00
f2ad74b2-9d25-4aea-aa6a-048942091289	garden_screen_opened	garden_tab	\N	\N	2026-09-11 08:42:44.323776+00
999f045f-5428-4fe7-9c29-79b0bc4bd326	unknown	promo_event_soon:491423b4-0791-4041-858e-3fb9c9327493	\N	\N	2026-09-11 08:56:42.587278+00
cab1af23-bcd7-4576-bbfc-d4e86f95c9e5	unknown	promo_event_soon:491423b4-0791-4041-858e-3fb9c9327493	\N	\N	2026-09-11 09:20:01.689118+00
bb9bf46c-ac8b-48ae-876a-6a3a0c227fca	garden_screen_opened	garden_tab	\N	\N	2026-09-11 09:20:24.29167+00
9ee3b1ab-69db-47d8-8c35-4766d35c19f0	garden_water_tapped		\N	\N	2026-09-11 09:20:39.757321+00
44a5052a-50eb-4a2e-8995-8e410524ab0e	garden_screen_opened	garden_tab	\N	\N	2026-09-11 12:27:31.678548+00
2327666a-7bb3-4d32-9fe7-1437dfe4931c	garden_screen_opened	garden_tab	\N	\N	2026-09-11 13:22:04.909802+00
57d6b4f9-7975-48d5-8ccd-fcd58d0c96a5	garden_screen_opened	garden_tab	\N	\N	2026-09-12 16:23:05.469757+00
77b4a192-1823-465b-8e81-e863f5539d79	garden_water_tapped		\N	\N	2026-09-12 16:23:15.408477+00
a72bcf93-fa9c-491e-9ae5-7808a47540b1	garden_screen_opened	garden_tab	\N	\N	2026-09-12 16:28:44.184982+00
abe3a567-8fd5-4144-a52d-1b7e78a6c6d5	garden_screen_opened	garden_tab	\N	\N	2026-09-13 08:23:47.556982+00
9018d970-d7f1-41b5-bfb5-b4647f6a726d	garden_screen_opened	garden_tab	\N	\N	2026-09-13 08:27:30.055989+00
c98b6b8b-080a-4b02-b999-7be58e5dd85c	unknown		\N	\N	2026-09-15 18:21:51.313245+00
06cce4aa-1e83-49f3-867a-0c5a83ae6d78	garden_screen_opened	garden_tab	\N	\N	2026-09-15 18:21:52.375785+00
d67c51c2-f678-4d13-b497-1e18f5b136e4	garden_water_tapped		\N	\N	2026-09-15 18:22:11.07021+00
c43a3f7e-e7d4-4dee-b4b3-4b1cfc2c92fc	garden_screen_opened	garden_tab	\N	\N	2026-09-16 04:29:57.460388+00
89eedbcb-f46e-4523-a547-fb945923f6d1	garden_water_tapped		\N	\N	2026-09-16 04:30:14.968556+00
2a6092e0-21b2-4d9f-bda1-213b495b45d1	unknown		\N	\N	2026-09-16 05:38:31.176538+00
7deef36c-eb4f-4659-8cea-6598144cff5d	garden_screen_opened	garden_tab	\N	\N	2026-09-16 05:38:32.231317+00
8d2b2ef8-bed9-4e9a-9be2-b93240c72e7d	garden_screen_opened	garden_tab	\N	\N	2026-09-16 05:39:12.582881+00
1708f34f-fb00-4150-b2f2-89aa6714ea29	garden_screen_opened	garden_tab	\N	\N	2026-09-16 11:22:56.242402+00
274b25e5-da6f-466f-82a7-8682a1161af4	garden_water_tapped		\N	\N	2026-09-16 11:23:05.988999+00
67727e72-cbc9-40a0-8919-5e5e7fdc98b5	garden_screen_opened	garden_tab	\N	\N	2026-09-17 12:09:00.016313+00
af6c549e-5cb2-408a-b91e-d6e0e74d8f96	garden_screen_opened	garden_tab	\N	\N	2026-09-17 12:22:38.180774+00
a5372153-86b4-4142-80a7-07a7debafc35	garden_water_tapped		\N	\N	2026-09-17 12:22:46.73234+00
1952053e-d85e-4964-869c-bb21e44db908	garden_screen_opened	garden_tab	\N	\N	2026-09-19 13:52:00.196503+00
721e366c-7f35-4295-885d-4ae0e3e2dfe7	garden_screen_opened	garden_tab	\N	\N	2026-09-19 13:52:20.24981+00
b544f53c-b74a-43b7-b945-ea1e4d29f25d	garden_screen_opened	garden_tab	\N	\N	2026-09-20 05:44:21.206432+00
a3d2e4df-b11c-4276-85eb-8d821d75038d	garden_screen_opened	garden_tab	\N	\N	2026-09-20 12:09:26.555606+00
bf519d2a-acfa-4ef3-94a7-dcd89ba46ea2	garden_screen_opened	garden_tab	\N	\N	2026-09-20 14:24:01.625771+00
1a32b6d7-5757-4275-abd0-3c6ccf910bc3	garden_screen_opened	garden_tab	\N	\N	2026-09-20 14:30:13.446091+00
520b853b-7e99-44cc-8068-c4124cfe7c8a	garden_screen_opened	garden_tab	\N	\N	2026-09-20 14:30:48.829927+00
fad64cc7-028a-44ed-9502-2c08d6373189	garden_screen_opened	garden_tab	\N	\N	2026-09-20 15:32:06.736617+00
d4c6f62d-a9b7-4d90-8490-716b311a5070	garden_water_tapped		\N	\N	2026-09-20 15:32:21.246379+00
d287493c-40c9-447d-9875-c46ebc537899	garden_screen_opened	garden_tab	\N	\N	2026-09-20 15:33:36.094838+00
bb9f10be-428c-4c94-86c0-a5fafa04c3b0	garden_screen_opened	garden_tab	\N	\N	2026-09-20 15:34:08.570328+00
92c7a8b8-33a1-44e7-98d2-c6eab7bc5456	garden_water_tapped		\N	\N	2026-09-20 15:34:17.710472+00
f83daa71-77c3-4f7f-b2fb-bbfa4c14c3a1	garden_screen_opened	garden_tab	\N	\N	2026-09-20 15:55:39.982927+00
fc5cc556-6403-426c-b91b-5f35207a0a40	garden_screen_opened	garden_tab	\N	\N	2026-09-20 17:05:59.549613+00
8a367140-33d8-49c3-8c9a-ca79a3d0ad16	garden_screen_opened	garden_tab	\N	\N	2026-09-21 10:09:38.75897+00
bc55bc28-fc80-41cf-be90-554994817c54	garden_screen_opened	garden_tab	\N	\N	2026-09-22 05:59:50.949329+00
9e78c985-ca04-4eab-93f6-372bba34b51c	garden_screen_opened	garden_tab	\N	\N	2026-09-23 09:06:37.771381+00
5f020800-ccf6-4080-b079-220a00df0b76	garden_screen_opened	garden_tab	\N	\N	2026-09-23 10:24:16.499547+00
d2ce11b0-bb8d-4584-94dd-31fcb0838472	garden_water_tapped		\N	\N	2026-09-23 10:24:27.544459+00
0f05b232-0bca-46e4-9ee4-e583bcc5977f	garden_harvest_tapped		\N	\N	2026-09-23 10:24:33.889208+00
ebc44b41-0178-4bae-b99f-c1c289a16d54	garden_screen_opened	garden_tab	\N	\N	2026-09-23 10:24:55.537199+00
76f1034c-2a2a-4d7e-b197-c5b48353f1b8	garden_screen_opened	garden_tab	\N	\N	2026-09-23 15:32:58.735262+00
2db9fc68-8a27-48e4-8e7a-ede40ef8d2bd	garden_screen_opened	garden_tab	\N	\N	2026-09-23 15:33:18.147482+00
270062c6-c3ad-40a3-b2a4-b08bc54ea420	garden_screen_opened	garden_tab	\N	\N	2026-09-23 15:36:43.020874+00
fa8cabe2-c045-407a-bcb5-fc44e801aa5d	garden_screen_opened	garden_tab	\N	\N	2026-09-23 15:36:49.251937+00
4549363e-3722-43dc-8e37-b8f7d917638c	garden_screen_opened	garden_tab	\N	\N	2026-09-23 15:39:34.210742+00
ae57169b-fee0-445c-8a82-10df6fc61456	garden_screen_opened	garden_tab	\N	\N	2026-09-24 08:48:30.110258+00
10086362-e3fa-46bc-8e8d-e28674b2ac3e	garden_screen_opened	garden_tab	\N	\N	2026-09-25 12:37:21.034891+00
be42a8e8-129d-4d51-a2cd-db7a301e4b3a	garden_screen_opened	garden_tab	\N	\N	2026-09-25 12:39:18.02896+00
9d161238-12b2-4d5f-b39b-c3d3d3b96daa	garden_water_tapped		\N	\N	2026-09-25 12:39:56.591224+00
99b201d3-7e90-464a-8939-e5e0434450d5	unknown		\N	\N	2026-09-25 16:16:27.111355+00
74156b03-4102-401f-bce9-6999118720d2	garden_screen_opened	garden_tab	\N	\N	2026-09-25 16:16:28.883096+00
3260fc81-d153-446b-b892-2952d2886f84	garden_water_tapped		\N	\N	2026-09-25 16:17:25.570689+00
fcafb6e5-4e8d-41ef-a00a-602b629597fa	garden_screen_opened	garden_tab	\N	\N	2026-09-26 15:04:59.899009+00
e9b483c0-3dee-42d0-a05e-20137b76a3f0	garden_water_tapped		\N	\N	2026-09-26 15:05:17.217479+00
7dee306e-a4ed-492c-bfa3-bfd378b4ff31	garden_screen_opened	garden_tab	\N	\N	2026-09-26 20:06:29.370086+00
3ff06570-7ed8-47f8-aaf6-ff64ccefc213	garden_screen_opened	garden_tab	\N	\N	2026-09-27 07:14:09.992042+00
59598d7f-c570-46c5-bd65-564890409e87	garden_screen_opened	garden_tab	\N	\N	2026-09-28 12:34:44.519264+00
329c772b-c51d-408b-a358-86938826f912	garden_water_tapped		\N	\N	2026-09-28 12:35:10.16189+00
c56393d6-fd3a-4f11-b3f9-ee624a3b1995	garden_screen_opened	garden_tab	\N	\N	2026-09-28 13:52:53.955901+00
ba2eeeba-d418-4cde-af5b-ccb8ffbc4b89	garden_screen_opened	garden_tab	\N	\N	2026-09-28 13:53:13.542497+00
f584e6ef-2376-474f-9918-ffaf5b79fb03	garden_screen_opened	garden_tab	\N	\N	2026-09-29 14:39:51.613293+00
ae074879-7651-4f85-adf3-dfc3ccef7d14	garden_water_tapped		\N	\N	2026-09-29 14:40:00.860502+00
63b3945b-0dd9-4853-8c30-6fa194c462a2	garden_screen_opened	garden_tab	\N	\N	2026-09-29 14:40:05.68147+00
30c34b59-7cdd-4dac-b071-8f1f3046d316	garden_screen_opened	garden_tab	\N	\N	2026-09-30 17:12:56.839756+00
bcf08fef-a173-46ed-9910-c8a5aee94d96	garden_water_tapped		\N	\N	2026-09-30 17:13:20.511409+00
7e9b1956-bb52-4187-8ba4-52248b1597dc	garden_screen_opened	garden_tab	\N	\N	2026-10-01 07:26:09.467773+00
8629b39e-1051-498b-90d4-98110e9236ad	garden_water_tapped		\N	\N	2026-10-01 07:26:23.22573+00
ed5f8f92-c880-4edf-ab96-85a4ffb80178	garden_screen_opened	garden_tab	\N	\N	2026-10-02 10:43:10.706444+00
78382c7b-b396-4f2d-9b52-91136fb66a11	garden_water_tapped		\N	\N	2026-10-02 10:43:19.763828+00
165c502a-0c2e-4285-ac7b-19b135f901c7	garden_screen_opened	garden_tab	\N	\N	2026-10-03 12:06:39.694201+00
98e4810a-844a-47bf-8d76-b1db50790aca	garden_water_tapped		\N	\N	2026-10-03 12:08:21.271318+00
46a7ee49-9302-4336-b7a7-d65b094f8831	garden_screen_opened	garden_tab	\N	\N	2026-10-03 16:42:39.621769+00
04c1cbd2-8c5b-46c0-a280-e983a6a1a2cb	garden_screen_opened	garden_tab	\N	\N	2026-10-04 08:08:46.682857+00
86e4de32-6f4b-4172-81f8-880fad997da8	garden_screen_opened	garden_tab	\N	\N	2026-10-04 10:27:48.767342+00
0cef08fb-2fbe-466e-ae9c-e64511eb7e4a	garden_water_tapped		\N	\N	2026-10-04 10:28:14.204111+00
6d30c5cc-3ae5-405f-8051-06443783a0f0	unknown	promo_event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	\N	\N	2026-10-04 12:46:45.347401+00
033f4ba4-0888-4cd7-b5fa-cb2a58bae264	unknown		\N	\N	2026-10-05 23:46:22.034001+00
fe3810e1-f5a8-4115-a5f9-90ad90fb9f6e	garden_screen_opened	garden_tab	\N	\N	2026-10-05 23:46:23.147084+00
ca2714cb-49d6-43f0-a665-eaf0d3b69e21	garden_screen_opened	garden_tab	\N	\N	2026-10-06 09:37:40.172109+00
7d7e9666-3be7-48a1-8c29-d9f3fb8dead1	garden_water_tapped		\N	\N	2026-10-06 09:37:49.86339+00
379b8b86-a0db-4603-ac11-085e1691b91c	garden_screen_opened	garden_tab	\N	\N	2026-10-06 14:36:58.329549+00
46ffee6f-f775-470f-9338-b6dec2df6f45	garden_screen_opened	garden_tab	\N	\N	2026-10-06 14:37:22.660969+00
f27a6cb4-6f27-48ee-8f7f-0bd15377fbf6	garden_screen_opened	garden_tab	\N	\N	2026-10-06 14:37:46.510294+00
5b491583-2b54-41ac-8c67-55fb073ba9ec	unknown		\N	\N	2026-10-07 02:55:14.617823+00
1d118f57-03f7-4cbc-8185-9797c4d33637	garden_screen_opened	garden_tab	\N	\N	2026-10-07 02:55:14.768924+00
a218b7e8-f38b-4200-be15-a95a3fc4c53e	garden_screen_opened	garden_tab	\N	\N	2026-10-07 10:37:42.730427+00
524b160c-01bd-44ef-aedf-8a4a6dc8bf45	garden_screen_opened	garden_tab	\N	\N	2026-10-07 10:38:36.790418+00
8e2fdbf9-0bbe-4bfd-af19-4024aa9fe056	unknown		\N	\N	2026-10-08 02:31:26.404322+00
fed15f0d-df9c-41c3-a596-e1cd4f1dbe6e	garden_screen_opened	garden_tab	\N	\N	2026-10-08 02:31:27.528627+00
c9274665-b80c-4ebc-903a-b17f8bce0b4d	garden_water_tapped		\N	\N	2026-10-08 02:32:10.572135+00
42e07dd5-fbfa-445c-a1ea-c4cc9b1bfe2d	garden_screen_opened	garden_tab	\N	\N	2026-10-08 09:01:04.660406+00
da280f49-9018-4671-93db-fa2c5554cf56	garden_water_tapped		\N	\N	2026-10-08 09:01:14.554269+00
c8820438-1fd1-4eee-aca9-ef1d0ee26ab2	garden_screen_opened	garden_tab	\N	\N	2026-10-08 14:54:22.489004+00
138bee6d-4da7-43b2-a3d6-1851316f3ebc	garden_screen_opened	garden_tab	\N	\N	2026-10-08 14:54:26.039922+00
f61b9485-e306-4bdd-b19c-ff811e659f6b	garden_screen_opened	garden_tab	\N	\N	2026-10-09 11:27:56.899584+00
0819fdd7-065a-4f38-ae1b-ecaf641b9b68	garden_water_tapped		\N	\N	2026-10-09 11:28:06.035599+00
65d052ad-7c59-4d45-9b38-3d16200a061e	garden_screen_opened	garden_tab	\N	\N	2026-10-09 12:25:37.827586+00
2a84d9f7-d908-46da-9e27-f8a49495b133	garden_screen_opened	garden_tab	\N	\N	2026-10-10 12:34:26.384668+00
43522f20-4188-43f3-a482-4a9d260b4c81	garden_water_tapped		\N	\N	2026-10-10 12:34:36.807707+00
c0ffd40a-8c6d-4ac4-b517-6faa17101fa3	garden_screen_opened	garden_tab	\N	\N	2026-10-12 08:35:48.935088+00
fa3adc3f-5f76-49ce-aede-8e6d648e5365	garden_water_tapped		\N	\N	2026-10-12 08:35:57.489621+00
5e640628-2d84-4164-a19a-8e5afdf4f532	garden_screen_opened	garden_tab	\N	\N	2026-10-12 08:36:23.735682+00
536d4594-14b1-4acd-9165-3086425753d5	garden_screen_opened	garden_tab	\N	\N	2026-10-12 08:57:13.44486+00
90a733ff-24fa-49ed-9d63-fb748495d174	garden_screen_opened	garden_tab	\N	\N	2026-10-12 08:57:58.846247+00
d55d1d69-4468-4261-baab-cf5aad111471	unknown		\N	\N	2026-10-13 06:58:51.153197+00
e00d1e21-7eff-4d90-8893-fce2f304e1d4	garden_screen_opened	garden_tab	\N	\N	2026-10-13 06:58:52.233257+00
01c1a1bc-ed1f-459b-a170-b4df8d7d3658	garden_water_tapped		\N	\N	2026-10-13 06:59:05.092481+00
d66b0dff-bdea-433b-bfad-4e2bda538a58	garden_screen_opened	garden_tab	\N	\N	2026-10-13 07:00:31.382489+00
8fb757da-fa7c-48dc-b0e1-d2cf6d073a0d	checkout_started		\N	\N	2026-10-13 07:00:58.627613+00
b40e66ac-b1bd-490d-b992-cd2fd73dd6f9	garden_screen_opened	garden_tab	\N	\N	2026-10-13 07:02:42.350362+00
9895a557-7be7-41c8-9e3c-b33ab79972ba	checkout_started		\N	\N	2026-10-13 07:02:56.390345+00
c1a40a0c-dca6-4b28-a5b7-5927e5d638dc	garden_screen_opened	garden_tab	\N	\N	2026-10-13 08:48:42.246879+00
4a5b5f3a-0bbc-4800-87f8-5b4eb10d6db8	garden_water_tapped		\N	\N	2026-10-13 08:48:51.303266+00
b082b5a0-4aa2-4110-bd58-5e79ceb36e5d	garden_screen_opened	garden_tab	\N	\N	2026-10-13 11:02:28.381813+00
831a1e35-5851-469e-842a-db4b04ad053a	garden_screen_opened	garden_tab	\N	\N	2026-10-13 11:02:56.328911+00
aaeb58b6-d45a-4969-8abd-3fbfd5dc4c8d	unknown	promo_event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	\N	\N	2026-10-14 05:17:05.582317+00
a8878de5-1fce-4401-83f0-f57efe5c1a5f	unknown	promo_event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	\N	\N	2026-10-14 05:26:21.597919+00
f722bdf9-5a32-4023-94a4-92515dceb680	garden_screen_opened	garden_tab	\N	\N	2026-10-14 14:00:15.5006+00
21b5b6bd-024a-4b72-af39-a271c54e090a	garden_screen_opened	garden_tab	\N	\N	2026-10-15 09:00:44.040543+00
77b32b82-8293-4b41-a8c0-e3b6df085fd1	garden_water_tapped		\N	\N	2026-10-15 09:00:58.396715+00
7dd9d1e7-42e6-4422-8e8b-dc94fc9f901d	garden_screen_opened	garden_tab	\N	\N	2026-10-15 16:28:36.732441+00
10fe0d9a-3b38-4fb0-b305-3ebc96e68281	garden_water_tapped		\N	\N	2026-10-15 16:28:55.438478+00
922e75f7-de69-423e-a02d-a0cc1dcefa9d	garden_harvest_tapped		\N	\N	2026-10-15 16:29:02.450214+00
7608e4e2-0a0c-410a-beaa-4086b744791b	checkout_started		\N	\N	2026-10-16 05:14:20.419199+00
44c46d8e-c23f-470c-8856-287fb221dc3a	garden_screen_opened	garden_tab	\N	\N	2026-10-16 18:30:25.503644+00
7b57b516-3414-4344-aa1c-13da3b565d9b	garden_screen_opened	garden_tab	\N	\N	2026-11-03 11:16:45.788134+00
158d6965-5f8d-494b-8496-1a38b821ab52	garden_screen_opened	garden_tab	\N	\N	2026-11-03 13:47:53.667834+00
fb7ea6ce-3734-44ac-8692-e4ebcd941d2b	garden_screen_opened	garden_tab	\N	\N	2026-11-03 13:48:14.025609+00
a779d1aa-d3d0-49d8-acde-a10d107aa4fb	garden_screen_opened	garden_tab	\N	\N	2026-11-09 13:31:23.739581+00
8f60b8d7-65cf-46bc-b697-7dddc88d4ece	garden_screen_opened	garden_tab	\N	\N	2026-11-09 13:39:44.785342+00
1b659125-cdbb-4e48-a573-00d00c256dc8	garden_screen_opened	garden_tab	\N	\N	2026-11-28 03:27:30.307869+00
2c15ff2f-0e0e-4448-bd1b-2f6e0d570e4b	garden_screen_opened	garden_tab	\N	\N	2026-11-28 03:34:26.083283+00
31a99bfe-ca59-4fb2-b0b5-7ec1eba5ba3d	garden_screen_opened	garden_tab	\N	\N	2026-11-28 03:38:06.023687+00
12d5001f-30e3-4f78-9b98-d03532dc89fc	garden_screen_opened	garden_tab	\N	\N	2026-12-15 00:22:54.629224+00
d9892f78-ec2f-4369-8557-863b50398232	garden_screen_opened	garden_tab	\N	\N	2026-12-15 00:23:23.237889+00
55ca3cd6-00b8-4378-8e0e-904ce078a1a4	garden_screen_opened	garden_tab	\N	\N	2026-12-15 00:26:52.679521+00
585e0104-72ea-4386-b5fb-f83e6214d6fc	garden_screen_opened	garden_tab	\N	\N	2026-12-16 22:06:24.100905+00
fc55a05e-120c-4603-b808-9a6c5c0f9b4b	garden_screen_opened	garden_tab	\N	\N	2026-12-16 22:06:24.651961+00
3e93dd68-cf42-4d63-9633-9e28c8e3f241	garden_screen_opened	garden_tab	\N	\N	2026-12-17 00:00:37.45765+00
c894febc-5677-44f6-b07a-371f156f0777	garden_screen_opened	garden_tab	\N	\N	2026-12-17 03:10:04.479279+00
730bd0eb-5ed5-4b15-9c81-17a97bb0946d	garden_screen_opened	garden_tab	\N	\N	2026-12-17 03:43:46.751242+00
c06b0e8c-1353-42c4-8eb4-60acc28d8a79	garden_screen_opened	garden_tab	\N	\N	2026-12-17 03:57:04.773379+00
c54925fd-aaca-497d-98b3-046cd8c399d6	garden_screen_opened	garden_tab	\N	\N	2026-12-17 04:57:09.907089+00
400b3bcb-2f63-4cb5-95e4-a3156de32843	garden_screen_opened	garden_tab	\N	\N	2026-12-17 05:17:40.838345+00
3f472a12-3436-4af9-8d8a-63755bcfbb2f	garden_screen_opened	garden_tab	\N	\N	2026-12-17 05:56:55.911185+00
a1ac2584-5d35-45dd-9920-f7097d32febb	garden_screen_opened	garden_tab	\N	\N	2026-12-17 06:27:43.166739+00
1158f777-f712-4ba4-ade3-0689776b2250	garden_screen_opened	garden_tab	\N	\N	2026-12-17 07:23:52.995643+00
6781be06-e427-4d7b-91a6-db03ffc4bb64	garden_screen_opened	garden_tab	\N	\N	2026-12-17 08:03:51.245212+00
54737f4b-66bb-4a8f-9a3f-e886b1323b3f	garden_screen_opened	garden_tab	\N	\N	2026-12-17 08:29:31.027459+00
593b9cd8-b7ae-41ae-9e97-4276f57b51b6	garden_screen_opened	garden_tab	\N	\N	2026-12-17 09:20:26.603877+00
\.


--
-- Data for Name: delivery_zones; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.delivery_zones (id, name, name_en, fee, min_order, eta_min, eta_max, is_active, sort_order, created_at, updated_at) FROM stdin;
7c89e973-8180-4ceb-838b-24b2efddd1b8	Паттайя	Pattaya	0	0	30	45	f	0	2026-08-07 16:36:34.405161+00	2026-08-10 12:24:38.947224+00
2c13ff9d-5167-4018-922a-5ace8f2ba487	Сритхану	Srithanu	80	0	30	60	t	3	2026-08-10 12:24:38.947224+00	2026-08-10 12:24:38.947224+00
e253fcc4-5164-48fd-a56b-4ede73638040	Хаад Рин	Haad Rin	50	0	20	40	t	2	2026-08-10 12:24:38.947224+00	2026-08-10 12:24:38.947224+00
0d38d0de-b208-4f64-a259-3716a85b163f	Тонгсала	Thong Sala	60	0	25	50	t	1	2026-08-10 12:24:38.947224+00	2026-08-10 12:24:38.947224+00
9c1b82ee-45ca-461b-bb74-44de8fb101ab	Боттл Бич	Bottle Beach	150	0	45	90	t	4	2026-08-10 12:24:38.947224+00	2026-08-10 12:24:38.947224+00
1aea39ac-faf7-420c-a1ea-8ff483e33a31	Самовывоз (Woody Weed)	Pickup at Woody Weed	0	0	15	15	t	0	2026-08-10 12:24:38.947224+00	2026-08-10 12:24:38.947224+00
\.


--
-- Data for Name: engagement_log; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.engagement_log (id, telegram_id, type, reference_id, sent_at, response) FROM stdin;
1	144022504	welcome	welcome_144022504	2026-04-12 11:18:30.176976	\N
2	8420420131	welcome	welcome_8420420131	2026-04-12 12:40:04.963394	\N
3	8420420131	garden_water	plant_1775986229759_n6jic0ob2	2026-04-13 15:32:56.772413	\N
4	671473327	welcome	welcome_671473327	2026-04-13 15:32:57.216197	\N
5	144022504	garden_water	plant_1776012382406_1lalglwip	2026-04-14 08:25:23.588115	\N
6	435572800	welcome	welcome_435572800	2026-04-14 08:25:24.016604	\N
7	144022504	garden_water	plant_1776012382406_1lalglwip	2026-04-15 09:36:57.312667	\N
8	8420420131	garden_water	plant_1775986229759_n6jic0ob2	2026-04-15 09:36:57.750173	\N
9	671473327	garden_water	plant_1776170027864_mztnqk9e7	2026-04-15 12:50:44.161595	\N
10	6445259715	garden_water	plant_1776180476792_rcjm5pvqb	2026-04-16 05:02:09.16417	\N
11	144022504	garden_water	plant_1776012382406_1lalglwip	2026-04-16 14:37:22.810832	\N
12	8420420131	garden_water	plant_1775986229759_n6jic0ob2	2026-04-16 14:37:23.217774	\N
13	671473327	garden_water	plant_1776170027864_mztnqk9e7	2026-04-16 14:37:23.671284	\N
14	144022504	garden_water	plant_1776012382406_1lalglwip	2026-04-17 14:38:04.611334	\N
15	8420420131	garden_water	plant_1775986229759_n6jic0ob2	2026-04-17 14:38:05.022813	\N
16	671473327	garden_water	plant_1776170027864_mztnqk9e7	2026-04-17 15:19:13.412913	\N
17	6445259715	garden_water	plant_1776180476792_rcjm5pvqb	2026-04-18 05:24:52.898149	\N
18	6445259715	garden_water	plant_1776180476792_rcjm5pvqb	2026-04-20 05:30:12.301672	\N
19	144022504	garden_water	plant_1776012382406_1lalglwip	2026-04-20 08:43:30.850453	\N
20	6445259715	garden_water	plant_1776180476792_rcjm5pvqb	2026-04-21 08:07:12.105364	\N
21	671473327	garden_water	plant_1776170027864_mztnqk9e7	2026-04-21 08:07:12.534053	\N
22	144022504	garden_water	plant_1776012382406_1lalglwip	2026-04-21 11:00:04.200512	\N
23	8420420131	garden_water	plant_1775986229759_n6jic0ob2	2026-04-21 11:00:04.637502	\N
24	671473327	garden_water	plant_1776170027864_mztnqk9e7	2026-04-22 08:56:41.787251	\N
25	6445259715	garden_water	plant_1776180476792_rcjm5pvqb	2026-04-22 08:56:42.201829	\N
26	64112800	welcome	welcome_64112800	2026-04-22 08:56:42.710909	\N
27	8417088707	welcome	welcome_8417088707	2026-04-22 10:42:52.710652	\N
28	144022504	garden_water	plant_1776012382406_1lalglwip	2026-04-22 11:41:47.094816	\N
29	304410262	welcome	welcome_304410262	2026-04-22 12:06:16.71191	\N
30	64112800	garden_water	plant_1776787465145_dzkru02yi	2026-04-23 09:45:21.419846	\N
31	6445259715	garden_water	plant_1776180476792_rcjm5pvqb	2026-04-23 09:45:21.82378	\N
32	8420420131	garden_water	plant_1775986229759_n6jic0ob2	2026-04-23 09:45:22.216699	\N
33	671473327	garden_water	plant_1776170027864_mztnqk9e7	2026-04-23 09:45:22.62885	\N
34	134224325	welcome	welcome_134224325	2026-04-23 10:44:52.305422	\N
35	144022504	garden_water	plant_1776012382406_1lalglwip	2026-04-23 12:18:51.828655	\N
36	134224325	garden_water	plant_1776862681887_zofpx66c1	2026-04-24 13:15:30.282787	\N
37	671473327	garden_water	plant_1776170027864_mztnqk9e7	2026-04-24 13:15:30.704386	\N
38	8420420131	garden_water	plant_1776938552700_ghb522aj3	2026-04-24 13:15:31.100714	\N
39	64112800	garden_water	plant_1776787465145_dzkru02yi	2026-04-24 13:15:31.545979	\N
40	6445259715	garden_water	plant_1776180476792_rcjm5pvqb	2026-04-25 07:48:37.47914	\N
41	144022504	garden_water	plant_1776012382406_1lalglwip	2026-04-25 12:21:09.07773	\N
42	8420420131	garden_water	plant_1775986229759_n6jic0ob2	2026-04-25 15:35:07.309977	\N
43	671473327	garden_water	plant_1776170027864_mztnqk9e7	2026-04-25 15:35:07.786274	\N
44	64112800	garden_water	plant_1776787465145_dzkru02yi	2026-04-25 15:35:08.203118	\N
45	144022504	garden_water	plant_1776012382406_1lalglwip	2026-04-26 14:12:13.546941	\N
46	8745037971	welcome	welcome_8745037971	2026-04-26 14:12:13.952506	\N
47	6445259715	garden_water	plant_1776180476792_rcjm5pvqb	2026-04-28 04:43:57.210807	\N
48	8420420131	garden_water	plant_1775986229759_n6jic0ob2	2026-04-28 09:23:10.770468	\N
49	144022504	garden_water	plant_1776012382406_1lalglwip	2026-04-28 09:23:11.211867	\N
50	134224325	garden_water	plant_1776862681887_zofpx66c1	2026-04-28 09:23:11.636273	\N
51	64112800	garden_water	plant_1776787465145_dzkru02yi	2026-04-28 09:23:12.067838	\N
\.


--
-- Data for Name: event_bookings; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.event_bookings (id, event_id, telegram_id, seats, status, idempotency_key, order_id, created_at, updated_at, stars_paid, stars_tx_id, reminder_sent_at, username, first_name) FROM stdin;
1bcc760f-afc5-4f55-9c90-c7ccc22e6a25	e4973c1e-5aec-4fe5-8d40-1e1ce3bfbd19	8420420131	1	confirmed	secret_e4973c1e-5aec-4fe5-8d40-1e1ce3bfbd19_8420420131_1797437204819	\N	2026-12-16 16:06:44.987845+00	2026-12-16 16:06:44.987845+00	0	\N	\N	Best_WoodyWeed	Tim
1b61186a-dad3-4d2a-89fd-f5589a7090d0	eb99473c-8171-45d8-8261-b4dc3ad42eed	8420420131	1	confirmed	cal_eb99473c-8171-45d8-8261-b4dc3ad42eed_8420420131_1797497422996	\N	2026-12-17 08:50:23.110036+00	2026-12-17 08:50:23.110036+00	0	\N	2026-12-17 13:00:18.627304+00	Best_WoodyWeed	Tim
\.


--
-- Data for Name: event_comments; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.event_comments (id, event_id, telegram_id, username, comment, parent_comment_id, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: event_photos; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.event_photos (id, event_id, url, display_order, created_at) FROM stdin;
\.


--
-- Data for Name: event_quests; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.event_quests (id, event_id, quest_name, quest_name_en, checkpoint_order) FROM stdin;
\.


--
-- Data for Name: events; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.events (id, title, title_en, description, description_en, starts_at, ends_at, location_text, image_url, max_seats, price_baht, is_public, created_at, updated_at, price_stars, video_url, is_secret, confirmation_required, hidden_location, location_lat, location_lon, place_id, title_he, description_he) FROM stdin;
858dcd9e-3a12-4180-81e5-1acac2fa9d54	Barbecue 🍖 friends	Barbecue 🍖 friends 	A get-together with friends: grilling, chatting, and meeting new people! 🔥	A get-together with friends: grilling, chatting, and meeting new people! 🔥	2026-12-07 09:20:00+00	\N	📍 Secret location. You’ll receive the address one hour before the event	https://media-good-time-agency-130-17-9-230.sslip.io/woody-media/uploads/adfb2b01.webp	15	\N	t	2026-12-05 13:46:40.666684+00	2026-12-05 13:46:40.666684+00	\N	\N	t	f	f	\N	\N	\N	\N	\N
bf59a240-76dc-4989-9940-e1d0b38c5e07	Big NETWORKING	Big NETWORKING	Завтра собираем большую красивую встречу в красивом пространстве PRAYA 🦩\n\nЗакат, музыка, коктейли, еда и тот самый вайб ✨\n⸻\n\n📍PRAYA\n🕕 17:30\n\n⸻\n\nВ программе:\n\n• welcome на закате + DJ\n• организованный Нетворкинг \n• шоу и танцы\n• вкусный ужин\n• классные подарки от партнеров \n\n⸻\n\nЕсли вы с нами — мне дайте знак) \nи поставьте «+» в БИЗНЕС ЧАТ 🦩\n\nБуду рада увидеть ♥️	Завтра собираем большую красивую встречу в красивом пространстве PRAYA 🦩\n\nЗакат, музыка, коктейли, еда и тот самый вайб ✨\n⸻\n\n📍PRAYA\n🕕 17:30\n\n⸻\n\nВ программе:\n\n• welcome на закате + DJ\n• организованный Нетворкинг \n• шоу и танцы\n• вкусный ужин\n• классные подарки от партнеров \n\n⸻\n\nЕсли вы с нами — мне дайте знак) \nи поставьте «+» в БИЗНЕС ЧАТ 🦩\n\nБуду рада увидеть ♥️	2026-12-11 10:30:00+00	\N	PRAYA	https://media-good-time-agency-130-17-9-230.sslip.io/woody-media/uploads/fc9615b7.jpeg	30	1000.00	t	2026-12-10 08:54:38.868241+00	2026-12-16 10:39:07.840303+00	\N	\N	f	t	f	\N	\N	\N	\N	\N
eb99473c-8171-45d8-8261-b4dc3ad42eed	🔥 Pre-party before Groovy Tunes Unclave!	🔥 Pre-party before Groovy Tunes Unclave!	🔥 Собираем друзей перед Groovy Tunes Unclave!\n\nВ пятницу, 18 декабря, в 20:00 приглашаю всех в Woody Weedpecker на небольшое pre-party!\n\nВстретимся, пообщаемся, настроимся на вечеринку и поедем на Groovy Tunes Unclave большой дружной командой! 🪩\n\n🎟 Билеты на Groovy Tunes Unclave можно купить в Woody Weedpecker.\n\nБери друзей и присоединяйся — вместе веселее! 🙌	🔥 Pre-party before Groovy Tunes Unclave!\n\nJoin us at Woody Weedpecker on Friday, December 18, at 20:00. Let’s meet up, catch up and head to the party together as one big crew!\n\n🎟 Tickets for Groovy Tunes Unclave are available at Woody Weedpecker.\n\nBring your friends and join us! 🙌	2026-12-18 13:00:00+00	2026-12-18 15:00:00+00	Woodyweedpecker 	https://media-good-time-agency-130-17-9-230.sslip.io/woody-media/uploads/04282b59.webp	30	\N	t	2026-12-16 11:09:35.000183+00	2026-12-16 11:09:35.000183+00	\N	\N	f	f	f	\N	\N	\N	\N	\N
e4973c1e-5aec-4fe5-8d40-1e1ce3bfbd19	Secret Villa Party 🌴🔒	Secret Villa Party 🌴🔒	Секретная вечеринка на вилле 🌴🔒\n\nПриватная вилла, DJ, танцы, бар, вкусная еда и своя компания — собираемся на особенную ночь от Good Time Agency. Точную локацию сообщим после подтверждения бронирования.\n\n🎟 Обычный билет — 3 000 бат с человека\nВ стоимость входят вход на вечеринку, еда, бар и DJ-программа.\n\n👑 VIP-комната — 10 000 бат за комнату\nДля одного гостя, пары или небольшой компании до трёх человек. Наслаждайтесь вечеринкой и возвращайтесь в свой номер в любой момент, когда захочется отдохнуть.\n\nПосле последнего трека DJ оставайтесь ночевать на вилле. Утром вас ждёт завтрак — он включён в стоимость комнаты.\n\n📩 Для бронирования билетов и VIP-комнат пишите нам. Количество мест ограничено!	A private villa, a DJ, dancing, a bar, delicious food and great company — join Good Time Agency for a special night. The exact location will be shared once your booking is confirmed.\n\n🎟 Standard ticket — THB 3,000 per person\nIncludes party entry, food, bar service and the DJ programme.\n\n👑 VIP room — THB 10,000 per room\nFor one guest, a couple or a small group of up to three people. Enjoy the party and return to your own room whenever you feel like taking a break.\n\nAfter the DJ’s final track, stay overnight at the villa. Breakfast awaits you in the morning — included in the room price.\n\n📩 Message us to book tickets or a VIP room. Limited availability!	2026-12-23 11:00:00+00	\N	Secret Villa Party 🌴🔒	https://media-good-time-agency-130-17-9-230.sslip.io/woody-media/uploads/cb4b68ce.jpeg	30	3000.00	t	2026-12-16 11:27:30.328503+00	2026-12-16 11:34:20.034943+00	\N	https://media-good-time-agency-130-17-9-230.sslip.io/woody-media/uploads/4f6a2bdc.mp4	t	f	f	\N	\N	\N	\N	\N
\.


--
-- Data for Name: game_config; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.game_config (id, is_enabled, reward_discount_percent, reward_bonus_points, reward_expiration_days, stages_config, updated_at) FROM stdin;
\.


--
-- Data for Name: game_high_scores; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.game_high_scores (telegram_id, high_score, updated_at, display_name) FROM stdin;
311668439	350	2026-08-08 13:47:22.364+00	Player 311668439
6596858482	109	2026-08-12 13:21:25.984+00	Player 6596858482
250330133	330	2026-08-18 15:12:56.171+00	Player 250330133
565855709	489	2026-08-20 01:42:42.35+00	Player 565855709
1022184	128	2026-08-20 17:12:19.666+00	Player 1022184
144022504	848	2026-08-26 09:34:33.364+00	Player 144022504
229866794	507	2026-09-03 14:29:49.189+00	Player 229866794
134224325	591	2026-09-13 08:25:28.195+00	Player 134224325
8420420131	1187	2026-10-08 14:56:08.76+00	Player 8420420131
468902464	367	2026-11-03 13:48:38.785+00	Player 468902464
\.


--
-- Data for Name: garden_config; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.garden_config (id, is_enabled, reward_discount_percent, reward_bonus_points, reward_expiration_days, updated_at) FROM stdin;
1	t	20	100	7	2026-08-29 05:12:36.035144+00
\.


--
-- Data for Name: garden_plants; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.garden_plants (id, user_id, strain_id, strain_name, current_stage, planted_at, is_completed, harvested_at, reward_claimed, water_count, last_watered_at, created_at, target_catalog, target_product_id, target_name, target_image_url, updated_at, reminder_sent_at, streak, max_streak, streak_last_watered_at, streak_broken_at) FROM stdin;
3bc258d3-f303-4bc4-92ec-7b7a3a883029	8420420131	colt-45	91 Octane	final	1780413710000	t	1781712495097	t	13	1781712493163	2026-06-07 10:56:15.107105+00	\N	\N	\N	\N	2026-08-05 12:18:17.288382+00	\N	0	0	\N	\N
95fd391d-e21e-402f-9dd9-58e0a10afc59	8420420131	ak-47	AK-47	final	1781712514437	t	1782118601589	t	13	1782118601111	2026-06-17 16:08:34.443324+00	\N	\N	\N	\N	2026-08-05 12:18:17.288382+00	\N	0	0	\N	\N
3c5cf3ab-b815-4735-be1c-e2c3170adf4e	144022504	39a8a9b5-d5c3-4f41-b8af-510a20b9a0c2	TROPICAL Z	final	1780932553883	t	1786741316211	t	13	1786741311443	2026-06-08 15:29:13.888455+00	\N	\N	\N	\N	2026-08-05 12:18:17.288382+00	1786740893435	3	3	1786741311443	\N
83f2d7db-d997-45b2-bfe8-0fcf672db7f0	8420420131	811d93b9-2f80-4004-8ae2-39585046a03e	BLACKBERRY	final	1784969010628	t	1787031145782	t	13	1786853027276	2026-07-25 08:43:30.637079+00	strain	811d93b9-2f80-4004-8ae2-39585046a03e	BLACKBERRY	https://bucket-production-0ae7.up.railway.app/media/uploads/2d4c6f9f.png	2026-08-05 12:18:17.288382+00	1787000093436	6	6	1786853027276	\N
4338f8c0-72eb-4213-beef-53fd7f32271d	8420420131	2c5bfa4b-5a55-49c6-8948-43ca618aa517	GUSHER × MAITAI	final	1787122418374	t	1790159068142	t	13	1790159061263	2026-08-19 06:53:38.375614+00	strain	2c5bfa4b-5a55-49c6-8948-43ca618aa517	GUSHER × MAITAI	https://bucket-production-0ae7.up.railway.app/media/uploads/51d4882e.png	2026-08-19 06:53:38.375614+00	1790113930900	1	8	1790159061263	\N
e2b32cbd-906c-4eab-ba59-3714e2d7e199	8420420131	b2c9daf6-c53a-406f-9f11-c340bee8253f	CAJUN MINTZ	final	1790435106819	t	1792081736681	t	13	1792081730075	2026-09-26 15:05:07.094647+00	strain	b2c9daf6-c53a-406f-9f11-c340bee8253f	CAJUN MINTZ	https://bucket-production-0ae7.up.railway.app/media/uploads/05879d22.jpg	2026-09-26 15:05:07.094647+00	1792060905611	1	6	1792081730075	\N
996a9a3d-8768-4d8d-b250-a75dfc93032c	7619113218	b2c9daf6-c53a-406f-9f11-c340bee8253f	CAJUN MINTZ	sprout	1790788388368	f	\N	f	1	1790788394509	2026-09-30 17:13:08.66525+00	strain	b2c9daf6-c53a-406f-9f11-c340bee8253f	CAJUN MINTZ	https://bucket-production-0ae7.up.railway.app/media/uploads/05879d22.jpg	2026-09-30 17:13:08.66525+00	1797725483932	1	1	1790788394509	\N
59d829be-4202-4027-a2be-740e31a42b01	671473327	eff225b5-56e1-47f9-b3da-0e6969ec2403	Mac 1	sprout	1787680616985	f	\N	f	1	1787680625958	2026-08-25 17:56:57.286564+00	strain	eff225b5-56e1-47f9-b3da-0e6969ec2403	Mac 1	https://bucket-production-0ae7.up.railway.app/media/uploads/72f85983.png	2026-08-25 17:56:57.286564+00	1797725483932	1	1	1787680625958	\N
4c716713-7ed3-4158-9254-16c68b251bfb	8357233221	joker-candy	Joker Candy	young_bush	1787499000890	f	\N	f	3	1789533010052	2026-08-23 15:30:00.893839+00	strain	joker-candy	Joker Candy	https://bucket-production-0ae7.up.railway.app/media/uploads/4f0e7830.png	2026-08-23 15:30:00.893839+00	1797725483932	1	1	1789533010052	\N
8c8876d6-24c9-4581-a67c-b84881dfca15	8994710774	eff225b5-56e1-47f9-b3da-0e6969ec2403	Mac 1	young_bush	1791109681806	f	\N	f	3	1792054853742	2026-10-04 10:28:02.10954+00	strain	eff225b5-56e1-47f9-b3da-0e6969ec2403	Mac 1	https://bucket-production-0ae7.up.railway.app/media/uploads/72f85983.png	2026-10-04 10:28:02.10954+00	1797725483932	1	1	1792054853742	\N
99715486-950d-4c94-9acb-3ccb9fc156d5	134224325	f749568b-58bc-4d1c-bffe-dd8ae1bf6dbe	Grinder Ceramic 3.0	first_leaf	1787200189712	f	\N	f	2	1789496526330	2026-08-20 04:29:49.713936+00	accessory	f749568b-58bc-4d1c-bffe-dd8ae1bf6dbe	Grinder Ceramic 3.0	https://bucket-production-0ae7.up.railway.app/media/uploads/6867f56c.jpg	2026-08-20 04:29:49.713936+00	1797725483932	1	1	1789496526330	\N
fe038488-4fd5-4f04-8863-0e899abf1616	5976826667	eff225b5-56e1-47f9-b3da-0e6969ec2403	Mac 1	seed	1790339978582	f	\N	f	0	\N	2026-09-25 12:39:38.868286+00	strain	eff225b5-56e1-47f9-b3da-0e6969ec2403	Mac 1	https://bucket-production-0ae7.up.railway.app/media/uploads/72f85983.png	2026-10-08 02:32:43.020143+00	1797725483932	1	1	1791426726541	\N
26800466-fadb-4457-b7a9-2fa20ce374b3	311668439	372fd6bb-7adc-4b0e-a3a1-8ffd5d5c4010	Slim Jim 	big_veg	1783663350459	f	\N	f	5	1789918337410	2026-07-10 06:02:30.462847+00	accessory	372fd6bb-7adc-4b0e-a3a1-8ffd5d5c4010	Slim Jim 	https://bucket-production-bdf5.up.railway.app/media/uploads/fae638a7.jpg	2026-08-05 12:18:17.288382+00	1797725483932	1	1	1789918337410	\N
70fee6d1-b5bd-4bfb-95d3-72525bac47c1	565855709	18428a26-eba0-4e2c-a73f-1758963fc2d6	Coca-Cola	young_bush	1786362507513	f	\N	f	3	1790353039175	2026-08-10 11:48:27.46559+00	\N	\N	\N	\N	2026-08-10 11:48:27.46559+00	1797725483932	1	1	1790353039175	\N
2bbedb8c-5bcc-477e-9bdc-3d8c08dccf0c	144022504	4c96e981-7da6-41e3-8770-0826c1e02391	BLUE NERDS	young_bush	1787029959857	f	\N	f	3	1787736655666	2026-08-18 05:12:39.860954+00	strain	4c96e981-7da6-41e3-8770-0826c1e02391	BLUE NERDS	https://bucket-production-0ae7.up.railway.app/media/uploads/1b5695ec.png	2026-08-18 06:17:33.768866+00	1797725483932	1	1	1787736655666	\N
80e58992-e6be-4a06-a855-594c2f5b752b	1464330678	3079ebef-afd3-48cf-8c3a-10b76458b66b	Super bong	first_leaf	1785337741104	f	\N	f	2	1787026158567	2026-07-29 15:09:01.107497+00	accessory	3079ebef-afd3-48cf-8c3a-10b76458b66b	Super bong	https://bucket-production-0ae7.up.railway.app/media/uploads/6ad2c3ae.jpeg	2026-08-05 12:18:17.288382+00	1797725483932	1	1	1787026158567	\N
80621b1c-c4a9-4774-8eaf-1ca9bde57bd4	999999999	6e207146-dcf2-4b97-ae98-808126c0e7cd	Hash Rockets	seed	1785950450283	f	\N	f	0	\N	2026-08-05 17:20:50.255429+00	\N	\N	\N	\N	2026-08-05 17:20:50.255429+00	1797725483932	0	0	\N	\N
cbcca523-0914-4bb5-a8de-dc7b2bb3978d	229866794	4c96e981-7da6-41e3-8770-0826c1e02391	BLUE NERDS	sprout	1787651845036	f	\N	f	1	1787651850862	2026-08-25 09:57:25.040425+00	strain	4c96e981-7da6-41e3-8770-0826c1e02391	BLUE NERDS	https://bucket-production-0ae7.up.railway.app/media/uploads/1b5695ec.png	2026-08-25 09:57:25.040425+00	1797725483932	1	1	1787651850862	\N
\.


--
-- Data for Name: garden_rewards; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.garden_rewards (id, plant_id, user_id, strain_id, strain_name, discount_percent, bonus_points, expires_at, is_used, created_at, target_catalog, target_product_id, scope, expiry_nudge_sent_at) FROM stdin;
99d66689-840e-481b-8c64-2340624c8831	3bc258d3-f303-4bc4-92ec-7b7a3a883029	8420420131	colt-45	91 Octane	10	100	1782317295097	f	1781712495097	\N	\N	cart	\N
fb4450bc-3cbe-49c0-bf11-d5a59ea5eaed	95fd391d-e21e-402f-9dd9-58e0a10afc59	8420420131	ak-47	AK-47	10	100	1782723401589	f	1782118601589	\N	\N	cart	\N
1cca030d-e0d3-4575-97c2-fe8f4acad61d	3c5cf3ab-b815-4735-be1c-e2c3170adf4e	144022504	39a8a9b5-d5c3-4f41-b8af-510a20b9a0c2	TROPICAL Z	10	100	1787346116211	f	1786741316211	\N	\N	cart	1787267341959
c10bc535-a0f4-4028-9dd1-7dce460ed792	83f2d7db-d997-45b2-bfe8-0fcf672db7f0	8420420131	811d93b9-2f80-4004-8ae2-39585046a03e	BLACKBERRY	10	100	1787635945782	f	1787031145782	strain	811d93b9-2f80-4004-8ae2-39585046a03e	product	1787552547367
633a2a17-67a5-4e66-bb8a-20a3cbc11a35	4338f8c0-72eb-4213-beef-53fd7f32271d	8420420131	2c5bfa4b-5a55-49c6-8948-43ca618aa517	GUSHER × MAITAI	20	100	1790763868142	f	1790159068142	strain	2c5bfa4b-5a55-49c6-8948-43ca618aa517	product	1790685705611
6c99247c-7d9d-40af-bb36-af9f955b7c12	e2b32cbd-906c-4eab-ba59-3714e2d7e199	8420420131	b2c9daf6-c53a-406f-9f11-c340bee8253f	CAJUN MINTZ	20	100	1792686536681	f	1792081736681	strain	b2c9daf6-c53a-406f-9f11-c340bee8253f	product	\N
\.


--
-- Data for Name: group_fact_posts; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.group_fact_posts (id, content_type, content_hash, strain_id, posted_at, message_id) FROM stdin;
\.


--
-- Data for Name: hunt_checkpoints; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.hunt_checkpoints (id, hunt_id, quest_place_id, checkpoint_order, qr_token, partner_reward_text, partner_logo_url, hint_text, is_active, created_at, name, lat, lon) FROM stdin;
cp-woody-shop	pirate-quest-phangan	woody-weed-shop	1	hunt:pirate-quest-phangan:cp-woody-shop:5f4ddbdaabfa5869	Free pirate quest map & sticker		Start your adventure at Woody Weed Shop in Thong Sala! 🏴‍☠️	t	2026-04-12 09:29:19.195301	\N	0	0
cp-amsterdam-bar	pirate-quest-phangan	amsterdam-bar	2	hunt:pirate-quest-phangan:cp-amsterdam-bar:0fd32d6b3dc84ec8	10% off your first drink		Find the famous Amsterdam vibes on the west coast 🌅	t	2026-04-12 09:29:19.202671	\N	0	0
cp-bottle-beach	pirate-quest-phangan	bottle-beach	3	hunt:pirate-quest-phangan:cp-bottle-beach:06ed60cc712ba66d	Free coconut water at the beach bar		Head to the most hidden beach paradise 🏝️	t	2026-04-12 09:29:19.207666	\N	0	0
cp-wat-phu-khao	pirate-quest-phangan	wat-phu-khao-noi	4	hunt:pirate-quest-phangan:cp-wat-phu-khao:b815b2e2da5554e1	Free incense and blessings		Visit the highest temple on the island ⛩️	t	2026-04-12 09:29:19.212721	\N	0	0
cp-the-sanctuary	pirate-quest-phangan	the-sanctuary	5	hunt:pirate-quest-phangan:cp-the-sanctuary:70f3971eb5c35e64	15% off any wellness treatment		Find inner peace at the legendary healing center 🧘	t	2026-04-12 09:29:19.217355	\N	0	0
cp-full-moon	pirate-quest-phangan	full-moon-party	6	hunt:pirate-quest-phangan:cp-full-moon:388799bce7e6f82a	Free body paint & glow sticks		The legendary party beach awaits you 🎉	t	2026-04-12 09:29:19.221966	\N	0	0
\.


--
-- Data for Name: lab_certificates; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.lab_certificates (id, strain_id, certificate_url, tested_at, thc_percent, cbd_percent, uploaded_by_telegram_id, created_at) FROM stdin;
\.


--
-- Data for Name: location_quest_locations; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.location_quest_locations (id, name, description, category, map_url, qr_token, is_active, is_final, created_at, sequence_order, name_en, description_en, slug) FROM stdin;
2	Точка 8: Смотровая скала	Весь остров как на ладони. Восьмая метка — у края.	pirate-quest		cc3cd898-1b6f-45b0-9013-0c351b819d5d	t	f	2026-09-20 14:22:32.026804+00	8	Point 8: Viewpoint Rock	The whole island at a glance. The eighth mark is at the edge.	pq-08
3	Точка 1: Сливовый залив	Начало пути. Найди метку у воды и отсканируй QR.	pirate-quest		0b1820a0-9d25-4468-96c2-8f80377af4e8	t	f	2026-09-20 14:22:32.026804+00	1	Point 1: Plum Bay	Where the trail begins. Find the mark by the water and scan the QR.	pq-01
4	Точка 9: Секретный пляж	Предпоследняя. Дальше — только сокровище.	pirate-quest		8acd7ed0-489b-4f5e-8d4b-3e296292d242	t	f	2026-09-20 14:22:32.026804+00	9	Point 9: The Secret Beach	The second to last. After this, only the treasure.	pq-09
5	Точка 7: Рынок	Среди прилавков — метка. Спроси, если не найдёшь.	pirate-quest		f319913f-4949-40ba-a073-0f0c4a40f34b	t	f	2026-09-20 14:22:32.026804+00	7	Point 7: The Market	A mark among the stalls. Ask, if you cannot find it.	pq-07
6	Точка 6: Старый маяк	Он больше не светит, но всё ещё указывает путь.	pirate-quest		2fd84bad-9a98-447f-b117-5e6142705e94	t	f	2026-09-20 14:22:32.026804+00	6	Point 6: The Old Lighthouse	It no longer shines, but it still points the way.	pq-06
7	Точка 4: Пиратская бухта	Здесь прятали добычу. Теперь здесь прячут QR.	pirate-quest		6121b8bc-66ec-4c8d-bd9e-bf595b20efd0	t	f	2026-09-20 14:22:32.026804+00	4	Point 4: Pirate Cove	They hid the loot here. Now they hide the QR here.	pq-04
8	Точка 10: Сундук	Финал. Отсканируй — и награда твоя.	pirate-quest		3311fad2-be57-490d-9433-653eebb9a9ab	t	t	2026-09-20 14:22:32.026804+00	10	Point 10: The Chest	The end of the hunt. Scan it, and the reward is yours.	pq-10
9	Точка 3: Холм джунглей	Вверх по тропе. Наверху ждёт третья метка.	pirate-quest		f142d564-a5eb-4e1e-9251-3bb64163ccfe	t	f	2026-09-20 14:22:32.026804+00	3	Point 3: Jungle Hill	Up the trail. The third mark waits at the top.	pq-03
10	Точка 5: Водопад	Шум воды слышно раньше, чем видно метку.	pirate-quest		f1f9a023-f45f-4df2-b29b-a72813b850fd	t	f	2026-09-20 14:22:32.026804+00	5	Point 5: The Waterfall	You hear the water long before you see the mark.	pq-05
11	Точка 2: Тихая гавань	Лодки спят. Метка — там, где швартуются.	pirate-quest		cebad50d-0e53-4984-bea2-ca50c85b616b	t	f	2026-09-20 14:22:32.026804+00	2	Point 2: Quiet Harbour	The boats are asleep. The mark is where they moor.	pq-02
1	AuditLoc	x	location		9c42d54c-d5cb-4a8a-aa89-ed4f6c1ab373	t	f	2026-05-22 07:53:33.356787+00	0	\N	\N	\N
\.


--
-- Data for Name: loyalty_config; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.loyalty_config (id, config, progressive_cashback, happy_hour_enabled, happy_hour_discount, happy_hour_start, happy_hour_end, marketing_badges_hidden) FROM stdin;
1	{"gold_threshold": 30000, "happy_hour_end": 17, "referral_bonus": 200, "bronze_threshold": 3000, "happy_hour_start": 14, "silver_threshold": 10000, "gold_cashback_pct": 10, "happy_hour_enabled": false, "bronze_cashback_pct": 5, "happy_hour_discount": 10, "max_bonus_usage_pct": 30, "silver_cashback_pct": 7, "progressive_cashback": [2, 3, 4, 5, 6, 7, 8, 9, 10]}	[2,3,4,5]	f	10	18	21	f
\.


--
-- Data for Name: loyalty_idempotency_keys; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.loyalty_idempotency_keys (key, tx_id, telegram_id, created_at) FROM stdin;
\.


--
-- Data for Name: loyalty_profiles; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.loyalty_profiles (telegram_id, total_spent, bonus_balance, tier, referral_code, referred_by, referral_count, first_purchase_at, manager_telegram_id, is_blocked, created_at, age_verified, date_of_birth) FROM stdin;
123	0	0	none	BS9s0CTw	\N	0	\N	\N	f	2026-05-03 17:19:42.135533+00	f	\N
123456	0	0	none	ZClRRp3R	\N	0	\N	\N	f	2026-05-03 17:23:53.753985+00	f	\N
229866794	0	0	none	QXZDSTL7	144022504	0	\N	\N	f	2026-08-12 09:37:47.63703+00	f	\N
409972991	0	0	none	656SX62P	8420420131	0	\N	\N	f	2026-06-18 14:56:23.211958+00	f	\N
1838329014	0	0	none	8D7AKQYH	\N	0	\N	\N	f	2026-06-20 12:52:22.189745+00	f	\N
186899413	0	0	none	MAZMPC43	8420420131	0	\N	\N	f	2026-06-24 05:25:00.075019+00	f	\N
7738578804	0	0	none	5XFYC3P5	8420420131	0	\N	\N	f	2026-06-16 05:58:01.690485+00	f	\N
144022504	0	0	none	G5ZNKUBR	\N	0	\N	\N	f	2026-07-01 13:49:00.096438+00	f	\N
1885916984	0	0	none	26QBUJPE	\N	0	\N	\N	f	2026-07-07 08:38:09.710527+00	f	\N
466922870	0	0	none	VW436GXV	\N	0	\N	\N	f	2026-07-07 14:14:36.867788+00	f	\N
8745037971	0	0	none	8EAEC3RS	\N	0	\N	\N	f	2026-07-15 12:43:12.977083+00	f	\N
1727187678	0	0	none	CTYT8LBH	\N	0	\N	\N	f	2026-07-25 15:53:25.186294+00	f	\N
435572800	0	0	none	AR5962GR	\N	0	\N	\N	f	2026-07-28 05:31:59.16264+00	f	\N
114838676	0	0	none	ZY4MSA9W	\N	0	\N	\N	f	2026-07-28 09:06:50.874937+00	f	\N
1464330678	0	0	none	A5PCPTHQ	\N	0	\N	\N	f	2026-07-29 15:06:32.877925+00	f	\N
1416751909	0	0	none	H2SCJECP	\N	0	\N	\N	f	2026-07-29 15:19:27.539959+00	f	\N
671473327	0	0	none	7KWDJFVH	\N	0	\N	\N	f	2026-07-29 15:44:02.432899+00	f	\N
1000772769	0	0	none	D5DEX2NX	\N	0	\N	\N	f	2026-07-31 10:00:57.142439+00	f	\N
5605270968	0	0	none	HSZZ3PDF	\N	0	\N	\N	f	2026-07-31 10:06:51.115569+00	f	\N
96189718	0	0	none	FXSZG4M6	\N	0	\N	\N	f	2026-07-31 10:38:43.037925+00	f	\N
97464400	0	0	none	UBNA2CSH	671473327	0	\N	\N	f	2026-08-05 16:41:14.72336+00	f	\N
639315691	0	0	none	2YSR5J99	671473327	0	\N	\N	f	2026-08-05 17:01:42.209477+00	f	\N
1234567890	0	0	none	\N	\N	0	\N	\N	f	2026-08-05 17:13:29.382791+00	t	1990-01-01
999999999	990	0	none	\N	\N	0	2026-08-05 17:20:50.255429+00	\N	f	2026-08-05 17:14:31.723488+00	t	1995-05-05
888888888	0	0	none	\N	\N	0	\N	\N	f	2026-08-05 17:23:45.910339+00	t	1990-01-01
6445915421	0	0	none	EP3YTJRN	671473327	0	\N	\N	f	2026-08-05 16:26:43.411513+00	f	\N
136814395	0	0	none	A8LLQFNU	671473327	0	\N	\N	f	2026-08-06 06:01:36.376664+00	f	\N
5626590939	0	0	none	U83DCWNV	8420420131	0	\N	\N	f	2026-08-06 11:15:54.380558+00	f	\N
8106042855	0	0	none	UFVYWKH7	\N	0	\N	\N	f	2026-08-08 14:33:44.354578+00	f	\N
6596858482	0	0	none	M5DCJ6AX	\N	0	\N	\N	f	2026-08-09 15:09:53.804083+00	f	\N
318487400	0	0	none	L5EJRVZN	\N	0	\N	\N	f	2026-08-09 15:25:40.270694+00	f	\N
5879117743	0	0	none	2QFUD2B8	\N	0	\N	\N	f	2026-08-09 16:03:11.904539+00	f	\N
5106398937	0	0	none	ZKW5D7TY	\N	0	\N	\N	f	2026-08-09 18:19:10.133933+00	f	\N
7592200598	0	0	none	JUYYSSQ6	\N	0	\N	\N	f	2026-08-09 18:19:26.2985+00	f	\N
901033877	0	0	none	JDUZ6RSN	\N	0	\N	\N	f	2026-08-10 02:06:03.378753+00	f	\N
1093094449	0	0	none	VPPQZCX2	\N	0	\N	\N	f	2026-08-10 04:04:10.629244+00	f	\N
284352897	0	0	none	3DU8TKGK	\N	0	\N	\N	f	2026-08-10 06:45:30.601189+00	f	\N
453275682	0	0	none	NVSRXPDD	\N	0	\N	\N	f	2026-08-10 09:12:59.072823+00	f	\N
242699402	0	0	none	93KNZYS3	\N	0	\N	\N	f	2026-08-10 09:17:11.966244+00	f	\N
805063582	0	0	none	DDA9V6HZ	\N	0	\N	\N	f	2026-08-10 09:20:14.930761+00	f	\N
56624040	0	0	none	H3W88QRM	\N	0	\N	\N	f	2026-08-10 09:31:29.476232+00	f	\N
8143115922	0	0	none	ERVW5XAX	\N	0	\N	\N	f	2026-08-10 09:59:20.276356+00	f	\N
8359904386	0	0	none	R9YFD2SX	\N	0	\N	\N	f	2026-08-21 17:00:44.357058+00	f	\N
250330133	0	0	none	PCUG6V63	8420420131	0	\N	\N	f	2026-07-07 10:00:12.611266+00	f	\N
217642167	0	0	none	FFZVTQNB	\N	0	\N	\N	f	2026-08-10 13:16:32.927291+00	f	\N
334378941	0	0	none	EQ7GLZUQ	\N	0	\N	\N	f	2026-08-11 01:26:02.384972+00	f	\N
5976826667	0	0	none	JRMDP2JR	\N	0	\N	\N	f	2026-08-13 13:31:46.76723+00	f	\N
445951329	0	0	none	8DWW72FV	\N	0	\N	\N	f	2026-08-13 14:46:04.604156+00	f	\N
554155126	0	0	none	UF67EY8H	\N	0	\N	\N	f	2026-08-13 21:03:49.357149+00	f	\N
944399124	0	0	none	WTCPMZR3	8420420131	0	\N	\N	f	2026-08-14 04:26:52.294629+00	f	\N
8157886555	0	0	none	NZFVUE5X	8420420131	0	\N	\N	f	2026-08-15 13:14:25.029145+00	f	\N
88675577	0	0	none	6GLFVLS2	8420420131	0	\N	\N	f	2026-08-18 13:55:24.774417+00	f	\N
134224325	0	0	none	97VS623S	144022504	0	\N	\N	f	2026-08-05 06:54:50.140172+00	f	\N
764886234	0	0	none	B5MVCMNG	144022504	0	\N	\N	f	2026-08-20 04:29:34.887281+00	f	\N
8420420131	9695	0	bronze	0u3KYyAT	144022504	0	2026-06-06 12:51:26.186393+00	\N	f	2026-05-22 07:50:55.489478+00	f	\N
142190129	0	0	none	6R2CKAUN	144022504	0	\N	\N	f	2026-08-20 05:17:09.655406+00	f	\N
459617908	0	0	none	L9QM9CEY	144022504	0	\N	\N	f	2026-08-20 05:49:57.498185+00	f	\N
869487858	0	0	none	9RMQJWL3	\N	0	\N	\N	f	2026-08-20 08:37:46.822044+00	f	\N
8243862762	0	0	none	FQHGPE85	\N	0	\N	\N	f	2026-08-20 09:09:38.180887+00	f	\N
220932098	0	0	none	AN5ZFRQ2	\N	0	\N	\N	f	2026-08-20 10:27:11.794977+00	f	\N
342257832	0	0	none	LRY2SFFC	\N	0	\N	\N	f	2026-08-20 10:43:29.444093+00	f	\N
1022184	0	0	none	NTY7C9V9	\N	0	\N	\N	f	2026-08-20 17:08:14.804104+00	f	\N
38557196	0	0	none	J32ZU4ES	\N	0	\N	\N	f	2026-08-21 04:21:38.413017+00	f	\N
1276268856	0	0	none	TWX7XX56	\N	0	\N	\N	f	2026-08-21 04:22:41.897998+00	f	\N
706593119	0	0	none	ALVGV32J	\N	0	\N	\N	f	2026-08-21 10:16:47.696917+00	f	\N
252963859	0	0	none	WF8Q5PA5	\N	0	\N	\N	f	2026-08-21 10:36:30.079746+00	f	\N
5559516986	0	0	none	RVA27SR2	\N	0	\N	\N	f	2026-08-21 15:02:03.097317+00	f	\N
352344391	0	0	none	RP64KESM	\N	0	\N	\N	f	2026-08-23 13:00:06.575902+00	f	\N
428503959	0	0	none	LUV89KNU	\N	0	\N	\N	f	2026-08-23 14:56:40.156521+00	f	\N
8896834648	0	0	none	Z92UWPWN	8420420131	0	\N	\N	f	2026-08-23 15:26:01.848874+00	f	\N
8357233221	0	0	none	FRDA7TBA	8420420131	0	\N	\N	f	2026-08-23 15:26:02.364934+00	f	\N
8570682718	0	0	none	TAKKNTG5	\N	0	\N	\N	f	2026-08-24 13:05:04.862892+00	f	\N
210052469	0	0	none	WBWK7TT5	144022504	0	\N	\N	f	2026-08-25 13:35:28.941992+00	f	\N
23520120	0	0	none	KCASPT2T	\N	0	\N	\N	f	2026-08-25 14:35:57.52804+00	f	\N
105172340	0	0	none	3C72Y6XA	\N	0	\N	\N	f	2026-08-25 14:53:15.290064+00	f	\N
468902464	0	0	none	CNDBT93U	8420420131	0	\N	\N	f	2026-07-29 17:56:33.849591+00	f	\N
311668439	0	0	none	ZGPFXTAM	8420420131	0	\N	\N	f	2026-07-15 11:54:46.992976+00	f	\N
565855709	100	2	none	PG2KAQMR	8420420131	0	2026-08-10 11:48:27.46559+00	\N	f	2026-08-05 16:23:48.338231+00	f	\N
586765569	0	0	none	BQ4F8EXN	\N	0	\N	\N	f	2026-08-25 15:57:34.987563+00	f	\N
272687906	0	0	none	V6BARLB6	\N	0	\N	\N	f	2026-08-26 06:02:33.642208+00	f	\N
170424279	0	0	none	FGXTRJ4K	\N	0	\N	\N	f	2026-08-26 06:47:12.183801+00	f	\N
68913625	0	0	none	ZUJT3DEM	\N	0	\N	\N	f	2026-08-26 07:19:51.635435+00	f	\N
940774022	0	0	none	B8QXGWRH	671473327	0	\N	\N	f	2026-08-26 15:00:21.071953+00	f	\N
6179488801	0	0	none	LM46FSW9	\N	0	\N	\N	f	2026-08-27 07:28:02.404591+00	f	\N
1036595048	0	0	none	MTSXM6Z4	8420420131	0	\N	\N	f	2026-08-27 14:38:35.998305+00	f	\N
982576023	0	0	none	9W3PULWW	144022504	0	\N	\N	f	2026-08-28 03:59:44.269784+00	f	\N
6264749288	0	0	none	THFN2QMQ	8420420131	0	\N	\N	f	2026-08-28 15:07:38.426507+00	f	\N
215512576	0	0	none	RFPKVULJ	\N	0	\N	\N	f	2026-08-31 09:19:28.444875+00	f	\N
8684261566	0	0	none	DGMVL5DX	435572800	0	\N	\N	f	2026-09-02 04:31:40.257275+00	f	\N
1059072621	0	0	none	9HHB4CK5	\N	0	\N	\N	f	2026-09-02 06:49:20.182239+00	f	\N
1005085602	0	0	none	PSPMKD2H	\N	0	\N	\N	f	2026-09-03 10:10:36.473739+00	f	\N
435495928	0	0	none	LEAHJC6C	\N	0	\N	\N	f	2026-09-05 11:05:45.970188+00	f	\N
2470029	0	0	none	SJVQDSR5	144022504	0	\N	\N	f	2026-09-07 02:02:30.821771+00	f	\N
103850635	0	0	none	7WXPZFVL	144022504	0	\N	\N	f	2026-09-07 11:26:26.470145+00	f	\N
1697882482	0	0	none	YVGM67F5	144022504	0	\N	\N	f	2026-09-07 20:11:35.919644+00	f	\N
6571881707	0	0	none	JYZUAJTW	\N	0	\N	\N	f	2026-09-09 11:52:17.002473+00	f	\N
1329110173	0	0	none	VM4WAVSF	\N	0	\N	\N	f	2026-09-12 10:01:58.288506+00	f	\N
609390306	0	0	none	SACYCEUP	8420420131	0	\N	\N	f	2026-09-17 12:07:58.005185+00	f	\N
205563889	0	0	none	D2UVAXA9	\N	0	\N	\N	f	2026-09-19 01:30:19.8945+00	f	\N
635651868	0	0	none	7QSMBELQ	8420420131	0	\N	\N	f	2026-09-19 09:22:01.30443+00	f	\N
90197648	0	0	none	KBFZ346F	\N	0	\N	\N	f	2026-09-19 11:06:14.584561+00	f	\N
830744943	0	0	none	Q3PV8HV2	565855709	0	\N	\N	f	2026-09-19 13:20:01.432079+00	f	\N
5537051407	0	0	none	BK4S9FMP	\N	0	\N	\N	f	2026-09-20 05:40:43.052623+00	f	\N
479975306	0	0	none	EWXLTBAF	8420420131	0	\N	\N	f	2026-09-20 06:37:09.556241+00	f	\N
8827038649	0	0	none	ATG2RUKN	\N	0	\N	\N	f	2026-09-22 05:55:05.369714+00	f	\N
36445446	0	0	none	LJM6XFWX	8420420131	0	\N	\N	f	2026-09-23 08:59:45.382314+00	f	\N
1406693245	0	0	none	UZJBET9N	565855709	0	\N	\N	f	2026-09-24 08:27:16.750284+00	f	\N
572887829	0	0	none	55KMC3DH	\N	0	\N	\N	f	2026-09-24 11:36:29.009602+00	f	\N
8016439369	0	0	none	E5L5ZWEW	8420420131	0	\N	\N	f	2026-09-27 07:13:17.586426+00	f	\N
1108646417	0	0	none	WJFFVTGJ	\N	0	\N	\N	f	2026-09-27 09:26:15.17982+00	f	\N
8778306858	0	0	none	42KEAPQP	8420420131	0	\N	\N	f	2026-08-05 13:53:57.140594+00	f	\N
559055602	0	0	none	WU2HJCKD	\N	0	\N	\N	f	2026-09-30 12:49:19.70018+00	f	\N
7619113218	0	0	none	AK44J2E7	8420420131	0	\N	\N	f	2026-09-30 17:12:18.233988+00	f	\N
7673883710	0	0	none	ZX28JY6E	\N	0	\N	\N	f	2026-10-02 11:07:16.831152+00	f	\N
8994710774	0	0	none	93AUYTXZ	8420420131	0	\N	\N	f	2026-10-04 10:24:40.088823+00	f	\N
8886835967	0	0	none	FXKB2VUP	565855709	0	\N	\N	f	2026-10-08 14:44:51.167096+00	f	\N
468967673	0	0	none	HLXN7NX9	8420420131	0	\N	\N	f	2026-10-10 12:33:06.843806+00	f	\N
329151974	0	0	none	JF3GXV7U	8420420131	0	\N	\N	f	2026-10-14 13:59:51.384051+00	f	\N
802109672	0	0	none	689LQ4RN	\N	0	\N	\N	f	2026-10-15 18:57:18.989932+00	f	\N
8148336328	0	0	none	NSLPED3H	8420420131	0	\N	\N	f	2026-10-16 09:58:11.894117+00	f	\N
6567963664	0	0	none	EQ4K4CK7	\N	0	\N	\N	f	2026-10-16 18:29:22.942216+00	f	\N
217424785	0	0	none	DALTUEQ9	8420420131	0	\N	\N	f	2026-10-15 16:46:22.08117+00	f	\N
688934363	0	0	none	E4CUM3DJ	8420420131	0	\N	\N	f	2026-08-10 01:53:21.749042+00	f	\N
568430382	0	0	none	E3B8E4ZW	8420420131	0	\N	\N	f	2026-11-03 13:51:23.562655+00	f	\N
417055688	0	0	none	SV6EE35N	8420420131	0	\N	\N	f	2026-10-09 12:26:25.423274+00	f	\N
9084266170	0	0	none	DSPCVJER	\N	0	\N	\N	f	2026-12-17 02:30:05.110962+00	f	\N
999000111	0	0	none	PBWPGDQX	\N	0	\N	\N	f	2026-12-17 03:16:56.674809+00	f	\N
\.


--
-- Data for Name: loyalty_tiers; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.loyalty_tiers (tier, name, min_points, discount_percent, points_multiplier, perks, icon, color) FROM stdin;
platinum	Платина	5000	15	2	{"Скидка 15%","Эксклюзивные сорта","Персональный менеджер"}	💎	#e5e4e2
diamond	Бриллиант	15000	20	2.5	{"Скидка 20%","VIP мероприятия","Подарки на день рождения"}	💠	#b9f2ff
woody	Woody Elite	50000	25	3	{"Скидка 25%","Именной сорт","Личные встречи с Вуди","Всё включено"}	🪵	#39ff14
bronze	Бронза	0	0	1	{"Накопление баллов"}	🥉	#cd7f32
silver	Серебро	500	5	1.2	{"Скидка 5%","Ранний доступ к новинкам"}	🥈	#c0c0c0
gold	Золото	2000	10	1.5	{"Скидка 10%","Бесплатная доставка","Приоритетная поддержка"}	🥇	#ffd700
\.


--
-- Data for Name: manager_commissions; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.manager_commissions (id, manager_id, order_id, order_total, commission_rate, commission_amount, client_telegram_id, created_at) FROM stdin;
\.


--
-- Data for Name: manager_payouts; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.manager_payouts (id, manager_id, amount, type, status, note, admin_note, created_at, completed_at) FROM stdin;
\.


--
-- Data for Name: managers; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.managers (telegram_id, name, username, ref_code, created_at, commission_rate) FROM stdin;
7738578804	Kook	\N	Kook1	2026-06-16 14:19:59.297958+00	10
671473327	Den	\N	\N	2026-06-17 09:33:55.10896+00	10
\.


--
-- Data for Name: message_history; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.message_history (id, chat_id, user_id, role, content, created_at) FROM stdin;
\.


--
-- Data for Name: notification_queue; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.notification_queue (id, telegram_id, kind, payload, scheduled_at, processed_at, attempts, created_at) FROM stdin;
cf6f5e4b-e846-4567-96f7-a557cb62b96a	144022504	friend_joined	{"referred_name": "Friend"}	2026-08-12 09:37:47.659369+00	2026-08-12 09:37:59.499469+00	0	2026-08-12 09:37:47.65937+00
b12cd989-0b39-4c11-981f-c993f2a15b4b	8420420131	friend_joined	{"referred_name": "Friend"}	2026-08-14 04:26:52.320605+00	2026-08-14 04:26:53.619813+00	0	2026-08-14 04:26:52.320607+00
8798ad74-85b3-4521-8de9-5ee581af8baf	8420420131	friend_joined	{"referred_name": "Friend"}	2026-08-15 13:14:25.055565+00	2026-08-15 13:14:53.680887+00	0	2026-08-15 13:14:25.055566+00
5c1c3cd8-4e60-47a2-9486-dcb0caed5de8	8420420131	friend_joined	{"referred_name": "Masha"}	2026-08-18 13:55:24.791879+00	2026-08-18 13:55:41.71322+00	0	2026-08-18 13:55:24.79188+00
dba08a86-1226-432b-b802-f6344cca9c1d	144022504	friend_joined	{"referred_name": "ПАВЕЛ"}	2026-08-20 04:27:52.497203+00	2026-08-20 04:28:02.13755+00	0	2026-08-20 04:27:52.497203+00
4be81e8f-1fce-4caa-b7b4-028ee654bf6d	144022504	friend_joined	{"referred_name": "Павел"}	2026-08-20 04:29:34.908098+00	2026-08-20 04:30:02.149144+00	0	2026-08-20 04:29:34.908098+00
cb1d459b-1bee-47dd-b5b2-4e0081a375bd	144022504	friend_watered	{"streak": 1, "referred_name": "ПАВЕЛ"}	2026-08-20 04:29:57.34025+00	2026-08-20 04:30:02.337185+00	0	2026-08-20 04:29:57.34025+00
805d1376-e682-49a0-bcf3-85db83826465	144022504	friend_joined	{"referred_name": "Tim"}	2026-08-20 04:43:22.455541+00	2026-08-20 04:43:32.139426+00	0	2026-08-20 04:43:22.455541+00
417806bf-5e88-4f38-8ed5-b64f377688ed	144022504	friend_joined	{"referred_name": "ИльяⓂ️"}	2026-08-20 05:17:09.674826+00	2026-08-20 05:17:32.139596+00	0	2026-08-20 05:17:09.674826+00
b16a7e8f-d0c0-4023-82a4-1f82eb37b32b	144022504	friend_joined	{"referred_name": "Vladislav"}	2026-08-20 05:49:57.516093+00	2026-08-20 05:50:02.190875+00	0	2026-08-20 05:49:57.516093+00
af02acb4-aa99-40b6-bf53-60698be13bc8	144022504	friend_watered	{"streak": 2, "referred_name": "Tim"}	2026-08-20 13:18:25.332799+00	2026-08-20 13:18:32.565884+00	0	2026-08-20 13:18:25.332799+00
982da952-e05f-4053-b86b-7b5e0b9cda42	144022504	friend_watered	{"streak": 3, "referred_name": "Tim"}	2026-08-22 10:17:42.948341+00	2026-08-22 10:18:02.480388+00	0	2026-08-22 10:17:42.948341+00
02687d63-2f06-4fae-9f4c-4da09223ae30	144022504	friend_watered	{"streak": 4, "referred_name": "Tim"}	2026-08-23 10:30:19.126255+00	2026-08-23 10:30:27.845236+00	0	2026-08-23 10:30:19.126255+00
4b38d570-a1f5-424f-a74e-749d69dceac5	8420420131	friend_joined	{"referred_name": "Артем"}	2026-08-23 15:26:01.875949+00	2026-08-23 15:26:27.545572+00	0	2026-08-23 15:26:01.87595+00
f8cbe180-c648-49aa-b9d5-5e9c3e9588ae	8420420131	friend_joined	{"referred_name": "Angy"}	2026-08-23 15:26:02.382982+00	2026-08-23 15:26:27.728833+00	0	2026-08-23 15:26:02.382982+00
5150afd6-bae5-47ef-802e-0869093cc013	8420420131	friend_watered	{"streak": 1, "referred_name": "Angy"}	2026-08-23 15:30:05.155716+00	2026-08-23 15:30:27.836806+00	0	2026-08-23 15:30:05.155716+00
325c3e6c-44cf-4f05-8c6f-098c80d7af48	144022504	friend_watered	{"streak": 5, "referred_name": "Tim"}	2026-08-24 12:11:59.618351+00	2026-08-24 12:12:27.872792+00	0	2026-08-24 12:11:59.618352+00
06e952ad-82f6-4bb2-b956-01a84851ea63	144022504	friend_watered	{"streak": 1, "referred_name": "Dmitry"}	2026-08-25 09:57:30.896274+00	2026-08-25 09:57:57.885945+00	0	2026-08-25 09:57:30.896274+00
c3606d7b-31eb-4f7d-9a23-a819f0a48b3f	144022504	friend_watered	{"streak": 6, "referred_name": "Tim"}	2026-08-25 13:02:42.467188+00	2026-08-25 13:02:57.549156+00	0	2026-08-25 13:02:42.467188+00
92c977d6-8839-45c5-974f-42c970137dea	144022504	friend_joined	{"referred_name": "Tony"}	2026-08-25 13:35:28.973878+00	2026-08-25 13:35:57.57946+00	0	2026-08-25 13:35:28.973878+00
6ee99387-296d-4617-853e-347d24b95a51	671473327	friend_joined	{"referred_name": "Aleksandr"}	2026-08-26 15:00:22.224389+00	2026-08-26 15:00:49.03411+00	0	2026-08-26 15:00:22.224389+00
b9dc3ddc-4c7e-4297-a41c-c79dec0f2bfc	144022504	friend_watered	{"streak": 7, "referred_name": "Tim"}	2026-08-27 09:27:41.879842+00	2026-08-27 09:27:49.552888+00	0	2026-08-27 09:27:41.879842+00
d159283a-92c1-42d4-86c7-3e17fd45b11e	8420420131	friend_joined	{"referred_name": "Artur"}	2026-08-27 14:38:37.486804+00	2026-08-27 14:38:42.533011+00	0	2026-08-27 14:38:37.486804+00
40f8897d-714a-438b-a7ee-d70ede9519fb	144022504	friend_joined	{"referred_name": "Sergej"}	2026-08-28 03:59:45.423311+00	2026-08-28 03:59:52.344312+00	0	2026-08-28 03:59:45.423312+00
43dc830a-ecba-49d3-8dd1-56330369e5c3	144022504	friend_watered	{"streak": 8, "referred_name": "Tim"}	2026-08-28 10:00:54.865786+00	2026-08-28 10:01:22.383759+00	0	2026-08-28 10:00:54.865787+00
0e4fd487-f8b4-40cd-904e-cf36f06ff0d1	8420420131	friend_joined	{"referred_name": "Luke"}	2026-08-28 15:07:39.62516+00	2026-08-28 15:07:52.935045+00	0	2026-08-28 15:07:39.62516+00
a3c83a38-dfc4-49c7-a355-e03f01f41568	8420420131	friend_watered	{"streak": 1, "referred_name": "Angy"}	2026-08-29 05:10:11.810945+00	2026-08-29 05:10:22.453824+00	0	2026-08-29 05:10:11.810945+00
bf8a35a2-83d1-43ea-8ef7-69dbca161e74	144022504	friend_watered	{"streak": 9, "referred_name": "Tim"}	2026-08-29 16:00:51.478055+00	2026-08-29 16:01:22.381219+00	0	2026-08-29 16:00:51.478056+00
81e762be-41e7-4ac5-a92e-d62b01fb79ce	8420420131	friend_watered	{"streak": 2, "referred_name": "Angy"}	2026-08-30 10:11:39.991048+00	2026-08-30 10:11:52.248196+00	0	2026-08-30 10:11:39.991048+00
8dbcaa7f-47b2-44f3-ba4f-4fab04233117	144022504	friend_watered	{"streak": 1, "referred_name": "ПАВЕЛ"}	2026-08-31 14:00:52.362652+00	2026-08-31 14:01:23.432115+00	0	2026-08-31 14:00:52.362653+00
e048f8ce-8a41-445a-8d30-e2bb155bbda0	8420420131	friend_watered	{"streak": 3, "referred_name": "Angy"}	2026-08-31 17:10:27.129439+00	2026-08-31 17:10:52.71494+00	0	2026-08-31 17:10:27.12944+00
d76760e6-ec4a-4181-bb08-ba66b5e7cdc2	144022504	friend_watered	{"streak": 1, "referred_name": "Tim"}	2026-09-01 04:20:52.861934+00	2026-09-01 04:21:22.566722+00	0	2026-09-01 04:20:52.861935+00
a58eee56-1c94-4fdd-97cc-ca7e337b0cb5	8420420131	friend_watered	{"streak": 4, "referred_name": "Angy"}	2026-09-02 01:00:39.177254+00	2026-09-02 01:00:52.303255+00	0	2026-09-02 01:00:39.177255+00
cd7d2c0a-fd6d-497a-9b1d-173f1cfb3b1f	435572800	friend_joined	{"referred_name": "Regina"}	2026-09-02 04:31:41.516663+00	2026-09-02 04:31:52.200366+00	0	2026-09-02 04:31:41.516663+00
9d0e2dc4-f8e7-45a1-b126-780a011096bf	144022504	friend_watered	{"streak": 2, "referred_name": "Tim"}	2026-09-02 10:00:42.29581+00	2026-09-02 10:00:52.657007+00	0	2026-09-02 10:00:42.295811+00
2e7668ea-e438-497d-84dd-b1878ed93bdb	8420420131	friend_watered	{"streak": 5, "referred_name": "Angy"}	2026-09-03 07:42:39.862806+00	2026-09-03 07:42:52.996669+00	0	2026-09-03 07:42:39.862807+00
b94a5afd-c2da-49c2-89b9-c3aadc0a1a93	144022504	friend_watered	{"streak": 3, "referred_name": "Tim"}	2026-09-03 10:23:01.846955+00	2026-09-03 10:23:22.64204+00	0	2026-09-03 10:23:01.846956+00
a2278af3-ddfc-46e3-9c38-f73665e4c0f4	144022504	friend_watered	{"streak": 1, "referred_name": "ПАВЕЛ"}	2026-09-03 12:08:39.990773+00	2026-09-03 12:08:52.575934+00	0	2026-09-03 12:08:39.990773+00
7ec61c87-27a9-4db4-8e2d-1fc8fcb3b211	144022504	friend_watered	{"streak": 4, "referred_name": "Tim"}	2026-09-04 18:52:49.930766+00	2026-09-04 18:53:18.929948+00	0	2026-09-04 18:52:49.930767+00
2411914f-40bc-4bd5-ba43-11bc1e327895	8420420131	friend_watered	{"streak": 6, "referred_name": "Angy"}	2026-09-05 06:01:58.853476+00	2026-09-05 06:02:19.074789+00	0	2026-09-05 06:01:58.853477+00
0a08e621-5249-40ca-9b25-4d0b500704ff	144022504	friend_watered	{"streak": 1, "referred_name": "Tim"}	2026-09-06 13:29:10.744643+00	2026-09-06 13:29:19.51256+00	0	2026-09-06 13:29:10.744644+00
7eab85df-3eca-45ba-bcc7-8c45c92f7644	144022504	friend_joined	{"referred_name": "Миша"}	2026-09-07 02:02:32.018111+00	2026-09-07 02:02:48.944986+00	0	2026-09-07 02:02:32.018112+00
f76e120d-a8d1-420c-b1b1-9b6afa81a7fd	8420420131	friend_watered	{"streak": 7, "referred_name": "Angy"}	2026-09-07 02:48:04.025719+00	2026-09-07 02:48:19.425392+00	0	2026-09-07 02:48:04.02572+00
5639e460-694b-4e1e-bfb7-93b2e5c2fd33	144022504	friend_joined	{"referred_name": "Андрей"}	2026-09-07 11:26:27.706354+00	2026-09-07 11:26:48.971843+00	0	2026-09-07 11:26:27.706354+00
472f939b-1a95-437c-9475-7864b14f59bb	144022504	friend_watered	{"streak": 2, "referred_name": "Tim"}	2026-09-07 17:18:49.725283+00	2026-09-07 17:19:19.358806+00	0	2026-09-07 17:18:49.725283+00
5b8cd7f6-e9b1-483a-8117-57bc91e237c2	144022504	friend_joined	{"referred_name": "Егор"}	2026-09-07 20:11:38.055725+00	2026-09-07 20:11:49.179595+00	0	2026-09-07 20:11:38.055725+00
55a190c6-30b5-413c-b36c-bfa591dc7d5d	8420420131	friend_watered	{"streak": 8, "referred_name": "Angy"}	2026-09-08 07:22:06.620325+00	2026-09-08 07:22:19.271667+00	0	2026-09-08 07:22:06.620326+00
c982ec0a-e05f-4fad-bae9-15b4805f9abe	144022504	friend_watered	{"streak": 3, "referred_name": "Tim"}	2026-09-08 19:03:42.107485+00	2026-09-08 19:03:49.431915+00	0	2026-09-08 19:03:42.107485+00
fa1af8ce-3204-4e23-b018-7efab3334e71	8420420131	friend_watered	{"streak": 9, "referred_name": "Angy"}	2026-09-10 04:23:48.337865+00	2026-09-10 04:24:18.945329+00	0	2026-09-10 04:23:48.337866+00
ef489486-59f2-4e24-829b-7eb2c66aeb91	144022504	friend_watered	{"streak": 4, "referred_name": "Tim"}	2026-09-10 12:48:29.080896+00	2026-09-10 12:48:49.109438+00	0	2026-09-10 12:48:29.080897+00
efc98710-be7d-4baa-93f9-ea07353f901e	8420420131	friend_watered	{"streak": 10, "referred_name": "Angy"}	2026-09-11 06:49:02.198082+00	2026-09-11 06:49:19.450932+00	0	2026-09-11 06:49:02.198083+00
b04cca1a-c7e7-4016-b34d-3e1507afbe70	144022504	friend_watered	{"streak": 1, "referred_name": "ПАВЕЛ"}	2026-09-11 09:20:35.920846+00	2026-09-11 09:20:49.147949+00	0	2026-09-11 09:20:35.920847+00
08f4bfd5-4eb9-4ee6-8bc8-0c965243f6a0	144022504	friend_watered	{"streak": 5, "referred_name": "Tim"}	2026-09-11 13:22:11.376402+00	2026-09-11 13:22:19.350396+00	0	2026-09-11 13:22:11.376402+00
eb1e523a-8821-493a-a9c5-124fa899272a	565855709	friend_joined	{"referred_name": "Ajax | KERYX"}	2026-10-08 14:47:19.163493+00	2026-10-08 14:47:46.772038+00	0	2026-10-08 14:47:19.163493+00
88f50943-5311-419e-b24f-c762aec9d5eb	144022504	friend_watered	{"streak": 2, "referred_name": "ПАВЕЛ"}	2026-09-12 16:23:13.158051+00	2026-09-12 16:23:18.801489+00	0	2026-09-12 16:23:13.158052+00
d79390a0-9266-4ca9-9f9a-bf77a9ed2452	144022504	friend_watered	{"streak": 3, "referred_name": "Tim"}	2026-10-09 11:28:03.179917+00	2026-10-09 11:28:16.72146+00	0	2026-10-09 11:28:03.179917+00
cc8be0c7-1393-4822-b5f7-3d5f713c7168	144022504	friend_watered	{"streak": 1, "referred_name": "ПАВЕЛ"}	2026-09-15 18:22:08.824842+00	2026-09-15 18:22:30.374352+00	0	2026-09-15 18:22:08.824842+00
e231c467-b43f-48f5-99f4-c601c361dd92	8420420131	friend_joined	{"referred_name": "∞"}	2026-10-09 12:26:26.940232+00	2026-10-09 12:26:46.784124+00	0	2026-10-09 12:26:26.940232+00
65058b97-3943-457e-ac1d-facf5e3135fd	8420420131	friend_watered	{"streak": 1, "referred_name": "Angy"}	2026-09-16 04:30:12.784782+00	2026-09-16 04:30:30.512562+00	0	2026-09-16 04:30:12.784783+00
9a49abac-9202-4077-8a40-9fe81a6ac3e6	8420420131	friend_joined	{"referred_name": "Andrey"}	2026-10-10 12:33:08.136408+00	2026-10-10 12:33:16.744287+00	0	2026-10-10 12:33:08.136408+00
a5c1c6c5-edd2-4065-af74-6b5de3a5e496	144022504	friend_watered	{"streak": 1, "referred_name": "Tim"}	2026-09-16 11:23:03.833228+00	2026-09-16 11:23:30.910829+00	0	2026-09-16 11:23:03.833229+00
5bb39f49-414f-4f6d-9551-78b0497e597d	8420420131	friend_joined	{"referred_name": "Vlad"}	2026-09-17 12:08:18.375488+00	2026-09-17 12:08:30.651012+00	0	2026-09-17 12:08:18.375489+00
19d9992b-e31f-469d-a57b-859726f770ad	144022504	friend_watered	{"streak": 4, "referred_name": "Tim"}	2026-10-10 12:34:34.541355+00	2026-10-10 12:34:46.81417+00	0	2026-10-10 12:34:34.541356+00
897caef9-1b22-49b8-a178-40c98108088a	144022504	friend_watered	{"streak": 2, "referred_name": "Tim"}	2026-09-17 12:22:44.544572+00	2026-09-17 12:23:00.41029+00	0	2026-09-17 12:22:44.544572+00
f9afb160-b04b-4692-b0a2-328c0c7ff891	144022504	friend_watered	{"streak": 5, "referred_name": "Tim"}	2026-10-12 08:35:55.203964+00	2026-10-12 08:36:17.042629+00	0	2026-10-12 08:35:55.203965+00
fc8cd264-22ad-4133-bc79-8da76f6daa67	8420420131	friend_joined	{"referred_name": "Arthur"}	2026-09-19 09:22:02.48316+00	2026-09-19 09:22:30.213118+00	0	2026-09-19 09:22:02.483161+00
35712b76-c71a-4ecb-a51c-9a854a7e8534	8420420131	friend_watered	{"streak": 1, "referred_name": "Precious"}	2026-10-13 06:59:02.806228+00	2026-10-13 06:59:16.974575+00	0	2026-10-13 06:59:02.806229+00
2f17a751-2752-41f6-aea8-9230f3d23ba2	565855709	friend_joined	{"referred_name": "S"}	2026-09-19 13:20:02.607953+00	2026-09-19 13:20:30.626468+00	0	2026-09-19 13:20:02.607954+00
bbdcf05b-b2f7-4b7c-ad60-b9cbdb61c04a	144022504	friend_watered	{"streak": 6, "referred_name": "Tim"}	2026-10-13 08:48:49.08768+00	2026-10-13 08:49:17.158209+00	0	2026-10-13 08:48:49.08768+00
2e63dac2-f412-4af8-a1b3-7d0a3876ef90	144022504	friend_watered	{"streak": 1, "referred_name": "Tim"}	2026-09-19 13:52:06.8787+00	2026-09-19 13:52:30.931363+00	0	2026-09-19 13:52:06.878701+00
dcef2ae3-5f98-4a86-9f50-d06ed82b2e03	8420420131	friend_joined	{"referred_name": "Anastasiya"}	2026-10-14 13:59:52.776731+00	2026-10-14 14:00:16.887479+00	0	2026-10-14 13:59:52.776731+00
d9e9a37c-7abe-4eca-8452-f4b33a6bec61	8420420131	friend_joined	{"referred_name": "Ekaterina"}	2026-09-20 06:37:10.637183+00	2026-09-20 06:37:20.131635+00	0	2026-09-20 06:37:10.637183+00
db72bafa-ae9e-4f11-8579-9bf9eaa0a126	8420420131	friend_watered	{"streak": 1, "referred_name": "Precious"}	2026-10-15 09:00:56.259353+00	2026-10-15 09:01:17.204623+00	0	2026-10-15 09:00:56.259354+00
7efb0788-1a47-4616-b3e1-7d37d8fb45cb	144022504	friend_watered	{"streak": 2, "referred_name": "Tim"}	2026-09-20 15:34:15.548628+00	2026-09-20 15:34:20.885417+00	0	2026-09-20 15:34:15.548628+00
05da0094-ab14-46f5-9f84-b03b59dc6281	144022504	friend_watered	{"streak": 1, "referred_name": "Tim"}	2026-10-15 16:28:53.011952+00	2026-10-15 16:29:16.967664+00	0	2026-10-15 16:28:53.011952+00
42d05208-ccc3-4ca7-be95-18f8cb6aca25	8420420131	friend_joined	{"referred_name": "Dino"}	2026-09-23 08:59:46.373179+00	2026-09-23 09:00:12.189477+00	0	2026-09-23 08:59:46.373179+00
78b6e049-923b-42bc-ae29-a065287a3a57	8420420131	friend_joined	{"referred_name": "Francis"}	2026-10-16 09:58:13.718176+00	2026-10-16 09:58:16.757079+00	0	2026-10-16 09:58:13.718176+00
67aea356-a085-4055-a909-3d9ea1579bfd	144022504	friend_watered	{"streak": 1, "referred_name": "Tim"}	2026-09-23 10:24:24.655742+00	2026-09-23 10:24:43.59669+00	0	2026-09-23 10:24:24.655742+00
eb5b14ad-0f34-496c-b5bc-bf1249940375	565855709	friend_joined	{"referred_name": "murmurmur"}	2026-09-24 08:27:18.279471+00	2026-09-24 08:27:29.729251+00	0	2026-09-24 08:27:18.279471+00
dee5d693-dae2-4458-b3d8-3fe067410d4a	144022504	friend_watered	{"streak": 1, "referred_name": "Tim"}	2026-09-26 15:05:14.946675+00	2026-09-26 15:05:35.557737+00	0	2026-09-26 15:05:14.946675+00
10d1d38e-e4ff-44e6-b9a4-cdf8dcfa6673	8420420131	friend_joined	{"referred_name": "Jo"}	2026-09-27 07:13:18.760138+00	2026-09-27 07:13:35.411507+00	0	2026-09-27 07:13:18.760138+00
a9e4d929-ea3f-4b5b-bdef-37f4fb120c20	8420420131	friend_joined	{"referred_name": "Arm"}	2026-09-27 16:21:51.729683+00	2026-09-27 16:22:05.210091+00	0	2026-09-27 16:21:51.729684+00
0646926d-d632-4ec7-8e0a-27f9c654fd83	144022504	friend_watered	{"streak": 2, "referred_name": "Tim"}	2026-09-28 12:35:07.967217+00	2026-09-28 12:35:35.933143+00	0	2026-09-28 12:35:07.967218+00
b3e19e9f-86a6-46d3-8526-04b0fbe7b929	8420420131	friend_joined	{"referred_name": "GS"}	2026-09-28 18:37:08.713739+00	2026-09-28 18:37:16.688397+00	0	2026-09-28 18:37:08.71374+00
7092dd65-b104-40ad-83c9-7aafd82b6f65	144022504	friend_watered	{"streak": 3, "referred_name": "Tim"}	2026-09-29 14:39:58.489048+00	2026-09-29 14:40:16.820924+00	0	2026-09-29 14:39:58.489048+00
6494c484-7d35-4d45-be5a-632aaf3e3db4	8420420131	friend_joined	{"referred_name": "Роман"}	2026-09-30 17:12:19.58938+00	2026-09-30 17:12:46.791556+00	0	2026-09-30 17:12:19.589381+00
e07ed0ed-895f-42cc-a9ca-9513c59c8c66	8420420131	friend_watered	{"streak": 1, "referred_name": "Роман"}	2026-09-30 17:13:17.510572+00	2026-09-30 17:13:46.707873+00	0	2026-09-30 17:13:17.510572+00
2b85a574-46d2-44f7-ab44-58bc9bb1b9bb	144022504	friend_watered	{"streak": 4, "referred_name": "Tim"}	2026-10-01 07:26:20.958583+00	2026-10-01 07:26:47.086981+00	0	2026-10-01 07:26:20.958583+00
88ff9dd0-0cf7-4252-b2f0-8f65d202da17	144022504	friend_watered	{"streak": 5, "referred_name": "Tim"}	2026-10-02 10:43:17.374373+00	2026-10-02 10:43:47.152744+00	0	2026-10-02 10:43:17.374374+00
173099e7-d21c-48ef-94f1-07bbb43969b6	144022504	friend_watered	{"streak": 6, "referred_name": "Tim"}	2026-10-03 12:08:18.877812+00	2026-10-03 12:08:47.198717+00	0	2026-10-03 12:08:18.877813+00
073e9478-ecbe-41f8-9a01-1c95c3d95bd2	8420420131	friend_joined	{"referred_name": "Precious"}	2026-10-04 10:24:41.671626+00	2026-10-04 10:24:46.778863+00	0	2026-10-04 10:24:41.671626+00
96fae4f8-473e-4bfa-9f94-fdb47d7b911c	8420420131	friend_watered	{"streak": 1, "referred_name": "Precious"}	2026-10-04 10:28:11.017809+00	2026-10-04 10:28:16.92702+00	0	2026-10-04 10:28:11.017809+00
d464efa7-dd88-47b9-947b-f63350a40617	144022504	friend_watered	{"streak": 1, "referred_name": "Tim"}	2026-10-06 09:37:47.519971+00	2026-10-06 09:38:17.119536+00	0	2026-10-06 09:37:47.519972+00
f0b6a35a-f4d0-40c5-a600-0230ee880d3c	144022504	friend_watered	{"streak": 2, "referred_name": "Tim"}	2026-10-08 09:01:12.102659+00	2026-10-08 09:01:17.358204+00	0	2026-10-08 09:01:12.102659+00
1d6eca90-a348-433e-9c51-06e0438808c6	8420420131	friend_joined	{"referred_name": "Юрий 🪬"}	2026-11-03 13:47:11.571056+00	2026-11-03 13:47:15.48156+00	0	2026-11-03 13:47:11.571057+00
f4f3b2e8-eb9d-4541-83b9-7624fc308d15	8420420131	friend_joined	{"referred_name": "Анастасия | YOGA🧚"}	2026-11-03 13:47:35.295736+00	2026-11-03 13:47:45.427168+00	0	2026-11-03 13:47:35.295737+00
40e44305-bdbe-4908-8f2a-590997318aa6	8420420131	friend_joined	{"referred_name": "M2ger"}	2026-11-03 13:48:05.919007+00	2026-11-03 13:48:15.492457+00	0	2026-11-03 13:48:05.919008+00
69e1c540-6cf4-461c-87d0-a26951dcfbf8	8420420131	friend_joined	{"referred_name": "Маг"}	2026-11-03 13:49:51.530176+00	2026-11-03 13:50:15.529764+00	0	2026-11-03 13:49:51.530176+00
f9cb3fa1-5409-450e-b7b4-845cf43c4b3d	8420420131	friend_joined	{"referred_name": "Евгений"}	2026-11-03 13:51:23.569733+00	2026-11-03 13:51:45.512809+00	0	2026-11-03 13:51:23.569734+00
\.


--
-- Data for Name: order_fraud_events; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.order_fraud_events (id, created_at, telegram_id, code, catalog, item_id, claimed_subtotal, expected_subtotal) FROM stdin;
\.


--
-- Data for Name: order_idempotency_keys; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.order_idempotency_keys (key, order_id, telegram_id, created_at) FROM stdin;
\.


--
-- Data for Name: orders; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.orders (id, telegram_id, customer_name, customer_phone, customer_telegram, items, subtotal, bonus_used, total, status, shop_id, created_at, stars_used, delivery_address, delivery_notes, age_confirmed, delivery_zone_id) FROM stdin;
38aa51ef-50f1-4bb1-86f2-cfc5a77bd3de	8420420131	E2E	\N	\N	[{"is_set": false, "is_tea": false, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": "ak-47", "is_tea_set": false, "strain_name": "AK-47", "accessory_id": null, "is_accessory": false, "accessory_name": null}]	100	0	100	confirmed	\N	2026-05-22 08:59:38.171584+00	0	\N	\N	f	\N
6b651cc6-a396-4815-9b00-5eb1bfdea73a	144022504	Dima	09898989	\N	[{"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 2.0, "set_name": null, "tea_name": null, "strain_id": "banana-fritter", "is_tea_set": null, "strain_name": "BANANA FRITTER", "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": "black-mamba", "is_tea_set": null, "strain_name": "Black Mamba", "accessory_id": null, "is_accessory": null, "accessory_name": null}]	1095	0	1095	pending	🏠 Woody Weed Pecker	2026-05-22 11:26:36.839299+00	0	\N	\N	f	\N
fe0a3d30-894a-4afa-b0fc-69b1f5403c61	8420420131	Tim	7676676767	\N	[{"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 4.0, "set_name": null, "tea_name": null, "strain_id": "banana-fritter", "is_tea_set": null, "strain_name": "BANANA FRITTER", "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 3.0, "set_name": null, "tea_name": null, "strain_id": "colt-45", "is_tea_set": null, "strain_name": "COLT 45", "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 2.0, "set_name": null, "tea_name": null, "strain_id": "dipz", "is_tea_set": null, "strain_name": "DIPZ", "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": "starter-kit", "tea_id": null, "quantity": 1.0, "set_name": "STARTER KIT", "tea_name": null, "strain_id": null, "is_tea_set": null, "strain_name": null, "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 2.0, "set_name": null, "tea_name": null, "strain_id": "black-mamba", "is_tea_set": null, "strain_name": "Black Mamba", "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": "la-ultra", "is_tea_set": null, "strain_name": "L.A ULTRA", "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": "mac-1", "is_tea_set": null, "strain_name": "MAC 1", "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": null, "is_tea_set": null, "strain_name": null, "accessory_id": "lighter-clipper", "is_accessory": null, "accessory_name": "Clipper Lighter"}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": null, "is_tea_set": null, "strain_name": null, "accessory_id": "papers-raw", "is_accessory": null, "accessory_name": "RAW Classic"}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": "tea-rooibos", "quantity": 1.0, "set_name": null, "tea_name": "Ройбуш", "strain_id": null, "is_tea_set": null, "strain_name": null, "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": "tea-black-assam", "quantity": 1.0, "set_name": null, "tea_name": "Чёрный Ассам", "strain_id": null, "is_tea_set": null, "strain_name": null, "accessory_id": null, "is_accessory": null, "accessory_name": null}]	6295	0	6295	confirmed	🏠 Woody Weed Pecker	2026-05-22 14:08:34.134424+00	0	\N	\N	f	\N
2c06caee-11b5-40c2-bc80-2f89c91c7c28	8420420131	Tim	5555555	Best_WoodyWeed	[{"is_set": null, "is_tea": null, "set_id": "starter-kit", "tea_id": null, "quantity": 1.0, "set_name": "STARTER KIT", "tea_name": null, "strain_id": null, "is_tea_set": null, "strain_name": null, "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": "pro-kit", "tea_id": null, "quantity": 1.0, "set_name": "PRO KIT", "tea_name": null, "strain_id": null, "is_tea_set": null, "strain_name": null, "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": "joker-candy", "is_tea_set": null, "strain_name": "Joker Candy", "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": "la-ultra", "is_tea_set": null, "strain_name": "L.A ULTRA", "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": "mac-1", "is_tea_set": null, "strain_name": "MAC 1", "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": "miami-vice", "is_tea_set": null, "strain_name": "MIAMI VICE", "accessory_id": null, "is_accessory": null, "accessory_name": null}]	3727.5	0	3727.5	confirmed	🏠 Woody Weed Pecker	2026-05-23 05:48:50.048293+00	0	\N	\N	f	\N
845da545-8f74-49bf-9619-803973ca139c	144022504	Дмитрий	+6692817381781	t27_dev	[{"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": "39a8a9b5-d5c3-4f41-b8af-510a20b9a0c2", "is_tea_set": null, "strain_name": "TROPICAL Z", "accessory_id": null, "is_accessory": null, "accessory_name": null}]	350	0	350	confirmed	🏠 Woody Weed Pecker	2026-05-31 19:41:18.44354+00	0	\N	\N	f	\N
e3f0d1a7-ff9e-4160-ba71-5332c791d73d	8420420131	Tim	+66994093571	Best_WoodyWeed	[{"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": "26edea08-928c-4774-9bbd-c5179e90587d", "is_tea_set": null, "strain_name": "Cherry Beans", "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": "6a344fa7-f0f4-42e9-ab88-0e9c6a6d3483", "is_tea_set": null, "strain_name": "SUSHI", "accessory_id": null, "is_accessory": null, "accessory_name": null}]	1200	0	1200	confirmed	🏠 Woody Weed Pecker	2026-06-02 15:19:54.813296+00	0	\N	\N	f	\N
868de697-3fbe-4194-867b-97ecbe8a8ff6	8420420131	Tom	99996666666	Best_WoodyWeed	[{"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": "colt-45", "is_tea_set": null, "strain_name": "91 Octane", "accessory_id": null, "is_accessory": null, "accessory_name": null}]	315	0	315	completed	🏠 Woody Weed Pecker	2026-06-02 15:21:50.162857+00	0	\N	\N	f	\N
4edb341d-46c8-4541-941b-09b257b62238	8420420131	Кк	112204119191919	Best_WoodyWeed	[{"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": "39a8a9b5-d5c3-4f41-b8af-510a20b9a0c2", "is_tea_set": null, "strain_name": "TROPICAL Z", "accessory_id": null, "is_accessory": null, "accessory_name": null}]	315	0	315	completed	🏠 Woody Weed Pecker	2026-06-06 19:12:49.702324+00	0	\N	\N	f	\N
ddec7821-4c3d-4f6b-8cb5-822c326bd50c	144022504	Дмитрий	+66690320422	t27_dev	[{"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": "colt-45", "is_tea_set": null, "strain_name": "91 Octane", "accessory_id": null, "is_accessory": null, "accessory_name": null}]	315	0	315	confirmed	🏠 Woody Weed Pecker	2026-06-07 05:08:37.86778+00	0	\N	\N	f	\N
21d0bb6b-83db-4fe5-9395-91a9940e5df5	8420420131	Ролл	85556	Best_WoodyWeed	[{"is_set": null, "is_tea": null, "set_id": "starter-kit", "tea_id": null, "quantity": 1.0, "set_name": "STARTER KIT", "tea_name": null, "strain_id": null, "is_tea_set": null, "strain_name": null, "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": "cdafc73a-6d78-4157-aade-c476e25c12ad", "is_tea_set": null, "strain_name": "London marker", "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": "2b6db071-972f-4545-a3e9-6ce9532383a8", "is_tea_set": null, "strain_name": "Devil Cherry", "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": "d968dd65-8966-479e-bc4e-0da141830e63", "is_tea_set": null, "strain_name": "Super Buff", "accessory_id": null, "is_accessory": null, "accessory_name": null}]	1725	0	1725	completed	🏠 Woody Weed Pecker	2026-06-14 10:29:13.475732+00	0	\N	\N	f	\N
f26de798-fe3b-449b-83fb-bc6154464c09	8420420131	Ccxc xxccvv	777788888888	Best_WoodyWeed	[{"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 2.0, "set_name": null, "tea_name": null, "strain_id": "8915fd5e-3387-48e8-9ec2-c864341b0b76", "is_tea_set": null, "strain_name": "Lemon Cherry Gelato", "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 2.0, "set_name": null, "tea_name": null, "strain_id": "2b6db071-972f-4545-a3e9-6ce9532383a8", "is_tea_set": null, "strain_name": "Devil Cherry", "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 2.0, "set_name": null, "tea_name": null, "strain_id": "6cc19642-4670-4806-8c29-9ba4bb5723e1", "is_tea_set": null, "strain_name": "MIMOSA x ORANGE PUNCH", "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 2.0, "set_name": null, "tea_name": null, "strain_id": "cdafc73a-6d78-4157-aade-c476e25c12ad", "is_tea_set": null, "strain_name": "London marker", "accessory_id": null, "is_accessory": null, "accessory_name": null}]	2800	0	2800	completed	🏠 Woody Weed Pecker	2026-06-17 16:04:25.289872+00	0	\N	\N	f	\N
fbf6e107-3a35-4fd2-82f0-4becc24eb665	8420420131	Tim	66884785	Best_WoodyWeed	[{"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 2.0, "set_name": null, "tea_name": null, "strain_id": "6cc19642-4670-4806-8c29-9ba4bb5723e1", "is_tea_set": null, "strain_name": "MIMOSA x ORANGE PUNCH", "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": "453061b8-31df-4ff3-95e7-33e2db75fd75", "is_tea_set": null, "strain_name": "MOTHER GORILLA", "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": "811d93b9-2f80-4004-8ae2-39585046a03e", "is_tea_set": null, "strain_name": "BLACKBERRY", "accessory_id": null, "is_accessory": null, "accessory_name": null}]	1400	0	1400	completed	🏠 Woody Weed Pecker	2026-06-21 16:38:55.659902+00	0	\N	\N	f	\N
29d8095b-036e-44c3-bb52-e6e5564ec3ab	8420420131	Tim	66668855	Best_WoodyWeed	[{"is_set": null, "is_tea": null, "set_id": "b2ec8f6f-acd0-46dd-8130-01fed0fa578d", "tea_id": null, "quantity": 1.0, "set_name": "☀️ ALL DAY PACK", "tea_name": null, "strain_id": null, "is_tea_set": null, "fulfillment": null, "strain_name": null, "accessory_id": null, "is_accessory": null, "accessory_name": null}]	3150	0	3140	completed	🏠 Woody Weed Pecker	2026-07-15 12:00:23.280639+00	10	\N	\N	f	\N
6ec5d143-21b8-42d3-bdce-59e98d160f11	\N	Test User	+66123456789	\N	[{"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": "ee6fda06-f7dd-455e-a2b8-dfb71fddb47d", "is_tea_set": null, "fulfillment": null, "strain_name": "DANTE INFERNO", "accessory_id": null, "is_accessory": null, "accessory_name": null}]	350	0	350	confirmed	Woody Weed Pecker	2026-07-24 11:57:43.884113+00	0	\N	\N	f	\N
3dce78b3-5ad5-4dd8-b05a-af4e8f9c219a	123456	Test User	+66123456789	\N	[{"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": "ee6fda06-f7dd-455e-a2b8-dfb71fddb47d", "is_tea_set": null, "fulfillment": null, "strain_name": "DANTE INFERNO", "accessory_id": null, "is_accessory": null, "accessory_name": null}]	350	0	350	pending	Woody Weed Pecker	2026-07-24 12:06:29.175562+00	0	\N	\N	f	\N
d96489b0-a7ef-4c84-813a-b74cd3808df9	8420420131	CxfCcxc	08877888	Best_WoodyWeed	[{"is_set": null, "is_tea": null, "set_id": "f877f94e-cb2b-4c88-a34c-d31d82fe32bc", "tea_id": null, "quantity": 1.0, "set_name": "👑 Kiefez Glass Tip Blunt", "tea_name": null, "strain_id": null, "is_tea_set": null, "fulfillment": null, "strain_name": null, "accessory_id": null, "is_accessory": null, "accessory_name": null}]	1620	0	1620	pending	🏠 Woody Weed Pecker	2026-07-24 12:07:38.504395+00	0	\N	\N	f	\N
7b0491de-9456-4188-ad48-d5e75885cea9	999999999	Test	+66999999999	testuser	[{"is_set": null, "is_tea": null, "set_id": "6e207146-dcf2-4b97-ae98-808126c0e7cd", "tea_id": null, "quantity": 1.0, "set_name": "Hash Rockets", "tea_name": null, "strain_id": null, "is_tea_set": null, "fulfillment": null, "strain_name": null, "accessory_id": null, "is_accessory": null, "accessory_name": null}]	990	0	990	completed	🏠 Woody Weed Pecker	2026-08-05 17:17:11.230409+00	0			f	\N
23333b1e-a57e-4f12-9285-d816157dfedb	888888888	New	+66888888888	newuser	[{"is_set": null, "is_tea": null, "set_id": "6e207146-dcf2-4b97-ae98-808126c0e7cd", "tea_id": null, "quantity": 1.0, "set_name": "Hash Rockets", "tea_name": null, "strain_id": null, "is_tea_set": null, "fulfillment": null, "strain_name": null, "accessory_id": null, "is_accessory": null, "accessory_name": null}]	990	0	990	confirmed	🏠 Woody Weed Pecker	2026-08-05 17:23:56.272573+00	0			f	\N
4e05e61c-3b68-4f64-90b6-f175343ef284	144022504	Dmitrii 	+66666666669	t27_dev	[{"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": "ee6fda06-f7dd-455e-a2b8-dfb71fddb47d", "is_tea_set": null, "fulfillment": null, "strain_name": "DANTE INFERNO", "accessory_id": null, "is_accessory": null, "accessory_name": null}]	350	0	350	pending	🏠 Woody Weed Pecker	2026-08-07 02:46:01.324699+00	0			f	\N
4095df91-a4db-4f01-aec1-d9628e205658	8420420131	 Bbvv. Vv	8888888888	Best_WoodyWeed	[{"is_set": null, "is_tea": null, "set_id": "42ad1171-ee7c-48a5-867f-ab5915f43ffd", "tea_id": null, "quantity": 2.0, "set_name": "🥜 New at WoodyWeedPecker — Snickers Cake!", "tea_name": null, "strain_id": null, "is_tea_set": null, "unit_price": 693.0, "fulfillment": null, "strain_name": null, "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": "6e207146-dcf2-4b97-ae98-808126c0e7cd", "tea_id": null, "quantity": 1.0, "set_name": "Hash Rockets", "tea_name": null, "strain_id": null, "is_tea_set": null, "unit_price": 990.0, "fulfillment": null, "strain_name": null, "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 2.0, "set_name": null, "tea_name": null, "strain_id": "ee6fda06-f7dd-455e-a2b8-dfb71fddb47d", "is_tea_set": null, "unit_price": 350.0, "fulfillment": null, "strain_name": "DANTE INFERNO", "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": "2b6db071-972f-4545-a3e9-6ce9532383a8", "is_tea_set": null, "unit_price": 350.0, "fulfillment": null, "strain_name": "Devil Cherry", "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": "fe346171-aa5b-4f88-93ed-8be0ec38aa6c", "tea_id": null, "quantity": 1.0, "set_name": "🎉 PARTY PACK", "tea_name": null, "strain_id": null, "is_tea_set": null, "unit_price": 3150.0, "fulfillment": null, "strain_name": null, "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": "18428a26-eba0-4e2c-a73f-1758963fc2d6", "quantity": 2.0, "set_name": null, "tea_name": "Coca-Cola", "strain_id": null, "is_tea_set": null, "unit_price": 50.0, "fulfillment": "takeaway", "strain_name": null, "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": "304f6b90-e75f-4d09-824f-535bd8cabfca", "quantity": 1.0, "set_name": null, "tea_name": "Americano coffee", "strain_id": null, "is_tea_set": null, "unit_price": 100.0, "fulfillment": "takeaway", "strain_name": null, "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": null, "is_tea_set": null, "unit_price": 200.0, "fulfillment": null, "strain_name": null, "accessory_id": "3d3edef2-5c71-474d-bd83-3fc6c3b56c6b", "is_accessory": null, "accessory_name": "Asia 420 United"}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": null, "is_tea_set": null, "unit_price": 200.0, "fulfillment": null, "strain_name": null, "accessory_id": "1d2336ac-368c-4282-9139-add488b04231", "is_accessory": null, "accessory_name": "Asia 420 United"}, {"is_set": null, "is_tea": null, "set_id": "8e3fd2d0-06ca-4007-afce-c9e3496757f7", "tea_id": null, "quantity": 1.0, "set_name": "WOODY’S SOMMELIER SELECTION  Personally Curated Premium Flower", "tea_name": null, "strain_id": null, "is_tea_set": null, "unit_price": 1995.0, "fulfillment": null, "strain_name": null, "accessory_id": null, "is_accessory": null, "accessory_name": null}]	9171	0	9171	pending	🏠 Woody Weed Pecker	2026-08-07 04:08:36.849294+00	0	  Bv	Vvvvbvv	f	\N
8d253107-0f3a-4af4-8e0e-cb3ea66f506f	8420420131	Тим 	+79163828050	Best_WoodyWeed	[{"is_set": null, "is_tea": null, "set_id": "fe346171-aa5b-4f88-93ed-8be0ec38aa6c", "tea_id": null, "quantity": 2.0, "set_name": "🎉 PARTY PACK", "tea_name": null, "strain_id": null, "is_tea_set": null, "unit_price": 3150.0, "fulfillment": null, "strain_name": null, "accessory_id": null, "is_accessory": null, "accessory_name": null}]	6300	0	6253	confirmed	🏠 Woody Weed Pecker	2026-08-09 13:18:28.301116+00	47	📍 9.693695, 100.075473	Сапессмм	t	\N
901554af-75d1-49f2-bbbd-0d57ba923714	565855709	Увааол	+5885585666	Chirackkk	[{"is_set": null, "is_tea": null, "set_id": null, "tea_id": "18428a26-eba0-4e2c-a73f-1758963fc2d6", "quantity": 2.0, "set_name": null, "tea_name": "Coca-Cola", "strain_id": null, "is_tea_set": null, "unit_price": 50.0, "fulfillment": "takeaway", "strain_name": null, "accessory_id": null, "is_accessory": null, "accessory_name": null}]	100	0	100	completed	🏠 Woody Weed Pecker	2026-08-10 11:39:35.314011+00	0			t	\N
6d761c4b-213a-4bce-beaa-ad6dd2277806	144022504	Dmitrii T27 DEV	+79933420465	t27_dev	[{"is_set": null, "is_tea": null, "set_id": "42ad1171-ee7c-48a5-867f-ab5915f43ffd", "tea_id": null, "quantity": 2.0, "set_name": "🥜 New at WoodyWeedPecker — Snickers Cake!", "tea_name": null, "strain_id": null, "is_tea_set": null, "unit_price": 693.0, "fulfillment": null, "strain_name": null, "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": "fe346171-aa5b-4f88-93ed-8be0ec38aa6c", "tea_id": null, "quantity": 1.0, "set_name": "🎉 PARTY PACK", "tea_name": null, "strain_id": null, "is_tea_set": null, "unit_price": 3150.0, "fulfillment": null, "strain_name": null, "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": "black-heavy-hit-pack", "tea_id": null, "quantity": 1.0, "set_name": "🌙 NIGHT PACK", "tea_name": null, "strain_id": null, "is_tea_set": null, "unit_price": 3150.0, "fulfillment": null, "strain_name": null, "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": "8e3fd2d0-06ca-4007-afce-c9e3496757f7", "tea_id": null, "quantity": 1.0, "set_name": "WOODY’S SOMMELIER SELECTION  Personally Curated Premium Flower", "tea_name": null, "strain_id": null, "is_tea_set": null, "unit_price": 1995.0, "fulfillment": null, "strain_name": null, "accessory_id": null, "is_accessory": null, "accessory_name": null}, {"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": "7ca37991-d52e-444f-89ce-3efb82c15870", "is_tea_set": null, "unit_price": 210.0, "fulfillment": null, "strain_name": "KING JUICE", "accessory_id": null, "is_accessory": null, "accessory_name": null}]	9891	0	9891	confirmed	🏠 Woody Weed Pecker	2026-08-10 12:56:19.496546+00	0	С		t	0d38d0de-b208-4f64-a259-3716a85b163f
bb1b5cce-e9a2-4a3b-b1b7-3fcc9b0a9f6f	8420420131	Тим 	+79163828050	Best_WoodyWeed	[{"is_set": null, "is_tea": null, "set_id": "black-heavy-hit-pack", "tea_id": null, "quantity": 1.0, "set_name": "🌙 NIGHT PACK", "tea_name": null, "strain_id": null, "is_tea_set": null, "unit_price": 3150.0, "fulfillment": null, "strain_name": null, "accessory_id": null, "is_accessory": null, "accessory_name": null}]	3150	0	3103	confirmed	🏠 Woody Weed Pecker	2026-08-14 13:17:47.64605+00	47	📍 9.712436, 99.987745	Сапессмм	t	2c13ff9d-5167-4018-922a-5ace8f2ba487
d74a47a0-0a94-427b-a058-223edb74df8a	144022504	Dmitrii T27 DEV	+79933420465	t27_dev	[{"is_set": null, "is_tea": null, "set_id": null, "tea_id": null, "quantity": 1.0, "set_name": null, "tea_name": null, "strain_id": "d1013041-393d-4f93-985d-1907351145a2", "is_tea_set": null, "unit_price": 244.99999999999997, "fulfillment": null, "strain_name": "DA FUNK", "accessory_id": null, "is_accessory": null, "accessory_name": null}]	244.99999999999997	0	244.99999999999997	rejected	🏠 Woody Weed Pecker	2026-08-18 14:38:05.347314+00	0	С		t	0d38d0de-b208-4f64-a259-3716a85b163f
\.


--
-- Data for Name: pirate_quest_config; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.pirate_quest_config (id, is_enabled, title, subtitle, prize_title, prize_description, prize_instruction, updated_at, cover_image_url) FROM stdin;
1	t	Таинственная пятка Дикого Дятла 	🏴‍☠️ Слушай сюда, палубная крыса! \n\nЕсли ты держишь в руках эту карту — значит, ты только что стал частью «Пиратского клада Woody Weedpecker». Дальше — только твоя воля и твои ноги.\n\n💀Путь один. Никаких скрытых развилок и запасных маршрутов — только тот путь, что начертан здесь, от первой метки до последней. Но это не значит, что будет легко: остров Пханган не разбирает, новичок ты в таких делах или старый морской волк — солнце печёт одинаково для всех.\n\n Каждый этап открывает следующий только тому, кто прошёл предыдущий честно, а не срезал путь. И да — конечная точка того стоит, обещаем.\n\nУдачи, штурвал мне в штакет!!!\n\nПервая подсказка у тебя на экране⛵	Пятка 	Очень большая пятка 		2026-09-22 17:25:52.210451+00	https://bucket-production-0ae7.up.railway.app/media/uploads/109a4667.jpg
\.


--
-- Data for Name: pirate_quest_prizes; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.pirate_quest_prizes (code, telegram_id, issued_at, redeemed_at, redeemed_by) FROM stdin;
\.


--
-- Data for Name: pirate_quest_progress; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.pirate_quest_progress (telegram_id, stage_id, scanned_at) FROM stdin;
8827038649	3	2026-09-22 07:58:54.161178+00
565855709	3	2026-09-22 12:52:52.003102+00
\.


--
-- Data for Name: pirate_quest_stages; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.pirate_quest_stages (id, stage_order, qr_token, name, description, hint, success_message, photo_url, map_image_url, lat, lon, map_url, is_active, created_at) FROM stdin;
3	1	4MN58SrPWgHQ8MCD	Омут воспоминаний  	Ориентируйся на подсказки и найди ключ к следующему этапу! 	District Haad Rin	Ну как тебе вид, матрос \nЯкорь ⚓️ мне в корму, каждый раз когда мы с Джо Ржавая Водичка срывали куш, первым делом рвали паруса в сторону Пхангана, обязательно поднимались сюда и пускали облака, приятно вспомнить\n\nВ своё время это место показал нам бывалый морской волк контрабандист, но не совсем волк. Почему то все называли его Дикий Дятел, но откуда идут корни этого имени, история умалчивает. Его команда и влияние было настолько велико, что количество его врагов было не меньше. Но на этом история обрывается. Дикий Дятел исчез, а его команду заживо сожгли на их же корабле. Жестоко, но никакой красивой истории за что его так, я не слышал. Ходят слухи что он припрятал где то на острове свой лучший товар, на чёрный день, если будут проблемы с деньгами.  \n\nПоследний раз, мы с ним разговаривали на каком то мысе, в доме из костей. Он часто упоминал, насколько дорог для него этот дом и как многое он для него сделал. \n\nДумаю стоит прогуляться по алее воспоминаний и посетить этот мыс  \n\n\n\n\n\n\n	/assets/uploads/d5800346.webp	https://bucket-production-0ae7.up.railway.app/media/uploads/8b05bcde.webp	\N	\N		t	2026-09-21 13:22:55.979463+00
2	2	QWsgaQVkcAWNqpV8	Новый этап				/assets/uploads/4ca15744.webp	https://bucket-production-0ae7.up.railway.app/media/uploads/e0aef42b.webp	\N	\N		t	2026-09-21 10:00:47.223421+00
\.


--
-- Data for Name: places; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.places (id, name, name_en, description, description_en, lat, lon, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: plant_rewards; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.plant_rewards (id, plant_id, user_id, strain_id, strain_name, discount_percent, bonus_points, expires_at, is_used, created_at) FROM stdin;
\.


--
-- Data for Name: profile_quest_entries; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.profile_quest_entries (telegram_id, quest_id, entered_at) FROM stdin;
\.


--
-- Data for Name: profile_quest_progress; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.profile_quest_progress (telegram_id, quest_id, stage_id, completed_at) FROM stdin;
8420420131	1	1	2026-09-23 15:56:29.134995+00
8827038649	1	1	2026-09-23 16:00:06.064524+00
565855709	1	1	2026-09-23 16:17:33.827813+00
8886835967	1	1	2026-10-08 14:46:26.023655+00
8886835967	1	2	2026-10-08 14:49:42.227387+00
8886835967	1	3	2026-10-08 15:07:13.009242+00
\.


--
-- Data for Name: profile_quest_stages; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.profile_quest_stages (id, quest_id, stage_order, title, body, image_url, code_hash, is_active, created_at, updated_at, title_en, body_en) FROM stdin;
1	1	1	Капитанская каюта	Е-е-е, брат, первое слово твоё: love! Ла-а-ав, ман… красиво звучит, да? Садись на песочек, ща расскажу байку. Если не усну.\n\nЖил-был Дикий Дятел, лучший контрабандист залива. Когда думал, он стучал пальцами по всему деревянному: по мачте, по бочке, по башке боцмана. Тук-тук-тук! Отсюда и кличка, бро. Половину добычи раздавал рыбакам, а мечтал о тихой лавке у моря, гамаке и чтоб никто не будил до обеда.\n\nИ вот одной полнолунной ночью в Haad Rin, когда музыка качала весь пляж, он увидел Мали. Дочка рыбака, жасмин в волосах, смех такой, что чайки забывали, куда летели. Оу, ман… Дятел аж стучать перестал!\n\nТолько была проблемка, бро. Отец отдал Мали за долги капитану Железному Сапогу. Это такой унылый тип, что носил кованые сапоги даже в плюс сорок. Каждую ночь пересчитывал золото и ни разу в жизни не улыбнулся. Ни разу, ман! Даже когда чайка ему на треуголку нагадила. Вот это скукота, тысяча чертей!\n\nОдин танец, и Дятел пропал с концами. Эту хижину он построил для Мали. Тут они мечтали, валялись в гамаке и считали ракушки, как будущие монеты. Одна, две… о, красивая… на чём я остановился? А, да.\n\nЧтобы выкупить Мали, Дятел стащил у Сапога целый сундук золота. А через неделю его корабль вспыхнул в заливе так, что было видно с каждого пляжа. Говорят, вместе с командой, сучьи потроха! Дятел и Мали исчезли, золото тоже. Кто поджёг, ман? Вот и я думаю…\n\nОтвет ищи в шикарном отеле в Haad Rin, где у Дятла была личная каюта. Где он стоит, я позабыл, дырявая моя башка. Был ром, был дым, потом кокос… короче, карта помнит лучше меня. Джа тебя храни, брат!\n\n— Твой старый друг, который помнит больше, чем говорит. Иногда 🏴‍☠️🇯🇲	/assets/uploads/eade009a.webp	d0dde724f12735ed43635e1cf669b207b43314dfaf1df3b00f869caa5f84fa0e	t	2026-09-23 15:35:36.724756+00	2026-10-08 14:46:55.846789+00	Сaptain's сabin	Ye-e-eah, bredren, di first word is yours: love! Lo-o-ove, mon… sound sweet, eh? Sit down on di sand, I tell yuh a tale. If I don't fall asleep.\n\nOnce upon a time dere was di Wild Woodpecker, di best smuggler in di bay. When him was tinkin', him tap him fingers on anyting wooden: di mast, a barrel, di bosun's head. Tap-tap-tap! Dat's where di name come from, bro. Half of every haul him give to di fishermen, an' him dream of a likkle shop by di sea, a hammock, an' nobody wakin' him before lunch.\n\nOne full-moon night in Haad Rin, when di music was shakin' di whole beach, him see Mali. A fisherman's daughter, jasmine in her hair, an' a laugh so sweet di seagulls forget where dem was flyin'. Oh, mon… di Woodpecker even stop tappin'!\n\nOnly one likkle problem, bro. Her father give Mali away for him debts to Captain Iron Boot. Such a gloomy fella, him wear iron-shod boots even when it hot like fire. Every night him count him gold an' never once in him life did him smile. Not once, mon! Not even when a seagull drop a gift on him hat. What a bore, a thousand devils!\n\nOne dance, an' di Woodpecker was gone for good. Him build dis hut for Mali. Here dem dream, swing in di hammock, an' count shells like future coins. One, two… oh, a pretty one… where was I? Ah, yeah.\n\nTo buy Mali's freedom, di Woodpecker steal a whole chest of gold from Iron Boot. An' one week later him ship go up in flames in di bay, so bright yuh could see it from every beach. Dem say di whole crew burn wid it, ye gutless bastards! Di Woodpecker an' Mali vanish, an' di gold too. Who set di fire, mon? Dat's what I'm wonderin'…\n\nLook for di answer in a fancy hotel in Haad Rin, where di Woodpecker had him private cabin. Where it stand, I forget, mi leaky old head. Dere was rum, dere was smoke, den a coconut… anyway, di map remember better dan me. Jah guide yuh, bredren!\n\n— Yuh old friend, who remember more dan him say. Sometimes 🏴‍☠️🇯🇲
3	1	3	WIN	Предъяви эту фотографию и карту для получения приза ☠️☠️☠️	/assets/uploads/0aa1a817.webp	ce8b672062bb88e0ba322e9b69b697d6d54e951e188c704f749bdfe17393a84f	t	2026-10-08 15:02:08.224249+00	2026-10-08 15:02:08.224249+00	WIN	Present this photo and the card to claim your prize ☠️☠️☠️
2	1	2	Дом Дикого Дятла	Йо-хо-хо, брат! Второе слово твоё: золото! Ты дошёл до конца, респект и уважуха, ман!\n\nЗдесь, в каюте, нашли записку почерком Мали:\n\n«Корабль подожгла я. Золото у меня. Прости. М.»\n\nЧто, думаешь, она кинула Дятла и смылась с баблом? Тысяча чертей, а вот и нет, бро!\n\nСлышишь? Тук-тук-тук… Это не дятел в лесу, ман. Дикий Дятел — это я, Woody Weedpecker! \n\nКорабль Мали подожгла по моей просьбе. Трюм был пустой, а команда сидела на берегу с ромом и жарила креветок на этом самом костре. Пусть Сапог думает, что мы сгорели, хе-хе. А золото Мали спрятала и пересчитала до последней монетки, она у меня такая. Хозяйственная, ман!\n\nLove и золото, бро. Любовь дала нам смелость, золото дало свободу. И мечта сбылась: мы бросили якорь, повесили гамак и открыли свою лавку. Сапог до сих пор топает по острову в своих железяках и ищет нас. Бедолага, ему бы просто расслабиться, ман!\n\nНу что, брат, история рассказана, но клад ещё не у тебя в кармане, хе-хе. Последнее слово я тебе скажу сам, ты его заслужил. Это то, что делает каждый, кто дошёл до конца: WIN!\n\nВведи win, и откроется последний этап. Там тебя ждёт билет на приз. Покажи его в магазине Woody Weedpecker вместе с картой на фудмаркете Пантип и забирай награду. И если за прилавком улыбнётся девушка с жасмином в волосах, передай привет от капитана. Только про гамак не говори, я там сейчас сплю.\n\nOne love, Джа с тобой, bless!\n\n— Капитан Woody Weedpecker 🏴‍☠️🇯🇲	/assets/uploads/eb4fe4fc.webp	ce8b672062bb88e0ba322e9b69b697d6d54e951e188c704f749bdfe17393a84f	t	2026-09-23 16:16:34.91445+00	2026-10-08 15:07:01.682704+00	Wild Woodpecker House	Yo-ho-ho, bredren! Di second word is yours: gold! Yuh reach di end, big respect, mon!\n\nRight here in di cabin dem find a note in Mali's handwriting:\n\n"I set the ship on fire. The gold is with me. Forgive me. M."\n\nWhat, yuh tink she leave di Woodpecker an' run off wid di cash? A thousand devils, no way, bro!\n\nHear dat? Tap-tap-tap… Dat's no woodpecker in di forest, mon. Di Wild Woodpecker is me, Woody Weedpecker! Mi name was on di map from di very start, an' yuh never even look. Ha-ha, yuh someting else, bredren!\n\nMali set di ship on fire 'cause I asked her to. Di hold was empty, an' di crew was sittin' on di shore wid rum, grillin' shrimp on dat very fire. Let Iron Boot tink we burn up, heh-heh. An' di gold Mali hide an' count to di very last coin, dat's mi girl. Always on top of tings, mon!\n\nLove an' gold, bro. Love give we courage, gold give we freedom. An' di dream come true: we drop anchor, hang a hammock, an' open we own shop. Iron Boot still stompin' round di island in him iron boots lookin' for we. Poor ting, him just need to relax, mon!\n\nSo, bredren, di tale is told, but di treasure not in yuh pocket yet, heh-heh. Di last word I give yuh meself, yuh earned it. It's what everybody does who make it to di end: WIN!\n\nEnter win an' di final stage gonna open. Yuh prize ticket waitin' for yuh dere. Show it together wid di map at di Woody Weedpecker shop in Pantip Food Market an' grab yuh reward. An' if a girl wid jasmine in her hair smile at yuh from behind di counter, tell her di captain say hi. Just don't mention di hammock, I'm sleepin' in it right now.\n\nOne love, Jah be wid yuh, bless!\n\n— Captain Woody Weedpecker 🏴‍☠️🇯🇲
\.


--
-- Data for Name: profile_quests; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.profile_quests (id, title, description, image_url, is_published, sort_order, created_at, updated_at, unlock_code_hash, title_en, description_en) FROM stdin;
1	Сокровища Дикого Дятла	Йоу-йоу, искатель! Разрази меня гром, Джа свидетель, а кокос мне в ухо!\n\nРаз карта у тебя в руках, ты в деле, брат. Добро пожаловать в «Пиратский клад Woody Weedpecker», респект тебе и уважуха до самых дредов!\n\nНа каждой метке тебя ждёт кодовое слово. Собери оба, ман, они откроют клад. Читай карту внимательно: узор, что кажется случайным, может оказаться подсказкой. А может, и нет, хе-хе. Это я рисовал, сам уже не помню. Срежешь путь — останешься с носом, акулий ты потрох!\n\nПервая метка ждёт у воды. Ищи песчаную косу и хижину из бамбука и ракушек. Если увидишь там спящего попугая, не буди, он мой. Там и начнётся байка, якорь мне в дреды!\n\nПопутного ветра и позитивных вибраций, ман. One love!\n\n— Woody Weedpecker, фудмаркет Пантип 🏴‍☠️🇯🇲	/assets/uploads/ae92f420.webp	t	1	2026-09-23 15:26:36.779145+00	2026-10-08 14:25:18.87493+00		Wild Woodpecker treasure	Yo-yo, seeker! Blow me down, Jah be mi witness, an' a coconut in mi ear!\n\nIf di map in yuh hands, yuh in di game, bredren. Welcome to di "Woody Weedpecker Pirate Treasure", big respect to yuh, all di way to mi dreads!\n\nAt every mark a code word waitin' for yuh. Collect both, mon, dem gonna unlock di treasure. Read di map careful: a pattern dat look random might be a clue. Or might not, heh-heh. I drew it meself an' I don't remember. Cut corners an' yuh get nuttin', ye shark-gutted fool!\n\nDi first mark waitin' by di water. Look for di sandbar an' di hut of bamboo an' shells. If yuh see a parrot sleepin' dere, don't wake him, him mine. Dat's where di tale begin, anchor in mi dreads!\n\nFair winds an' good vibes, mon. One love!\n\n— Woody Weedpecker, Pantip Food Market 🏴‍☠️🇯🇲
\.


--
-- Data for Name: promo_deliveries; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.promo_deliveries (dedup_key, telegram_id, status, detail, sent_at) FROM stdin;
event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	1022184	sent	\N	2026-08-24 08:18:45.849901+00
event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	38557196	sent	\N	2026-08-24 08:18:46.653469+00
event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	88675577	sent	\N	2026-08-24 08:18:47.360494+00
event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	134224325	sent	\N	2026-08-24 08:18:48.073084+00
event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	142190129	sent	\N	2026-08-24 08:18:48.847682+00
event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	220932098	sent	\N	2026-08-24 08:18:49.577909+00
event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	229866794	sent	\N	2026-08-24 08:18:50.302652+00
event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	242699402	sent	\N	2026-08-24 08:18:51.024166+00
event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	252963859	sent	\N	2026-08-24 08:18:51.790483+00
event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	284352897	sent	\N	2026-08-24 08:18:52.50833+00
event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	342257832	failed	blocked the bot	2026-08-24 08:18:53.176907+00
event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	352344391	sent	\N	2026-08-24 08:18:53.877607+00
event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	428503959	sent	\N	2026-08-24 08:18:54.583327+00
event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	453275682	sent	\N	2026-08-24 08:18:55.295588+00
event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	459617908	sent	\N	2026-08-24 08:18:56.089736+00
event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	565855709	sent	\N	2026-08-24 08:18:56.810107+00
event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	706593119	sent	\N	2026-08-24 08:18:57.520483+00
event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	764886234	sent	\N	2026-08-24 08:18:58.257594+00
event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	869487858	sent	\N	2026-08-24 08:18:58.954034+00
event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	1276268856	sent	\N	2026-08-24 08:18:59.652674+00
event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	1556563048	failed	blocked the bot	2026-08-24 08:19:00.325539+00
event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	5559516986	sent	\N	2026-08-24 08:19:01.034052+00
event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	8243862762	failed	blocked the bot	2026-08-24 08:19:01.705383+00
event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	8357233221	sent	\N	2026-08-24 08:19:02.595778+00
event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	8359904386	sent	\N	2026-08-24 08:19:03.295092+00
event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	8896834648	sent	\N	2026-08-24 08:19:03.982721+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	1022184	sent	\N	2026-08-26 15:27:34.358751+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	23520120	sent	\N	2026-08-26 15:27:35.673226+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	38557196	sent	\N	2026-08-26 15:27:36.920451+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	68913625	sent	\N	2026-08-26 15:27:38.240805+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	105172340	sent	\N	2026-08-26 15:27:39.507376+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	134224325	sent	\N	2026-08-26 15:27:40.626776+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	142190129	sent	\N	2026-08-26 15:27:41.702868+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	170424279	sent	\N	2026-08-26 15:27:42.785949+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	210052469	sent	\N	2026-08-26 15:27:43.97528+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	220932098	sent	\N	2026-08-26 15:27:45.122931+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	229866794	sent	\N	2026-08-26 15:27:46.448926+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	242699402	sent	\N	2026-08-26 15:27:47.549411+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	252963859	sent	\N	2026-08-26 15:27:48.670401+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	272687906	sent	\N	2026-08-26 15:27:49.766727+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	284352897	sent	\N	2026-08-26 15:27:50.856241+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	334378941	sent	\N	2026-08-26 15:27:51.925164+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	342257832	failed	blocked the bot	2026-08-26 15:27:52.973588+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	352344391	sent	\N	2026-08-26 15:27:54.028119+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	428503959	sent	\N	2026-08-26 15:27:55.12904+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	453275682	sent	\N	2026-08-26 15:27:56.211709+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	459617908	sent	\N	2026-08-26 15:27:57.29771+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	565855709	sent	\N	2026-08-26 15:27:58.411351+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	586765569	sent	\N	2026-08-26 15:27:59.489206+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	706593119	sent	\N	2026-08-26 15:28:00.597202+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	764886234	sent	\N	2026-08-26 15:28:01.697757+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	869487858	sent	\N	2026-08-26 15:28:02.774447+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	940774022	sent	\N	2026-08-26 15:28:03.845398+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	1276268856	sent	\N	2026-08-26 15:28:04.929369+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	1556563048	failed	blocked the bot	2026-08-26 15:28:05.981293+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	5559516986	sent	\N	2026-08-26 15:28:07.064217+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	8243862762	failed	blocked the bot	2026-08-26 15:28:08.119989+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	8357233221	sent	\N	2026-08-26 15:28:09.209241+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	8359904386	sent	\N	2026-08-26 15:28:10.286808+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	8570682718	sent	\N	2026-08-26 15:28:11.551504+00
strain:502beb0f-c326-4107-ad96-8773c21b846e	8896834648	sent	\N	2026-08-26 15:28:12.624447+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	1022184	sent	\N	2026-08-31 15:22:54.522304+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	23520120	sent	\N	2026-08-31 15:22:55.779261+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	38557196	sent	\N	2026-08-31 15:22:57.05405+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	68913625	sent	\N	2026-08-31 15:22:58.190248+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	105172340	sent	\N	2026-08-31 15:22:59.349229+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	134224325	sent	\N	2026-08-31 15:23:00.456134+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	142190129	sent	\N	2026-08-31 15:23:01.587279+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	170424279	sent	\N	2026-08-31 15:23:02.661227+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	210052469	sent	\N	2026-08-31 15:23:03.890566+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	215512576	sent	\N	2026-08-31 15:23:05.122855+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	217642167	sent	\N	2026-08-31 15:23:06.268445+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	220932098	sent	\N	2026-08-31 15:23:07.38762+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	229866794	sent	\N	2026-08-31 15:23:08.458984+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	242699402	sent	\N	2026-08-31 15:23:09.554168+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	252963859	sent	\N	2026-08-31 15:23:10.656296+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	272687906	sent	\N	2026-08-31 15:23:11.854857+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	284352897	sent	\N	2026-08-31 15:23:12.948197+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	334378941	sent	\N	2026-08-31 15:23:14.012492+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	342257832	failed	blocked the bot	2026-08-31 15:23:15.054035+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	352344391	sent	\N	2026-08-31 15:23:16.133851+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	459617908	failed	blocked the bot	2026-08-31 15:23:19.446828+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	586765569	sent	\N	2026-08-31 15:23:21.672277+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	869487858	sent	\N	2026-08-31 15:23:25.04666+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	1036595048	sent	\N	2026-08-31 15:23:28.24992+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	5559516986	sent	\N	2026-08-31 15:23:31.449944+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	8243862762	failed	blocked the bot	2026-08-31 15:23:34.63209+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	8570682718	sent	\N	2026-08-31 15:23:37.977268+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	428503959	sent	\N	2026-08-31 15:23:17.314503+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	565855709	sent	\N	2026-08-31 15:23:20.599832+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	706593119	sent	\N	2026-08-31 15:23:22.762036+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	940774022	sent	\N	2026-08-31 15:23:26.113043+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	1276268856	sent	\N	2026-08-31 15:23:29.31095+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	6179488801	sent	\N	2026-08-31 15:23:32.518755+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	8357233221	sent	\N	2026-08-31 15:23:35.694446+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	8896834648	sent	\N	2026-08-31 15:23:39.053402+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	453275682	sent	\N	2026-08-31 15:23:18.398253+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	764886234	sent	\N	2026-08-31 15:23:23.899806+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	982576023	sent	\N	2026-08-31 15:23:27.172783+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	1556563048	failed	blocked the bot	2026-08-31 15:23:30.369931+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	6264749288	sent	\N	2026-08-31 15:23:33.588366+00
event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	8359904386	sent	\N	2026-08-31 15:23:36.748735+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	1022184	sent	\N	2026-09-01 15:00:54.723943+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	23520120	sent	\N	2026-09-01 15:00:56.112861+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	38557196	sent	\N	2026-09-01 15:00:57.45005+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	68913625	sent	\N	2026-09-01 15:00:58.87711+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	105172340	sent	\N	2026-09-01 15:01:00.26635+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	134224325	sent	\N	2026-09-01 15:01:01.622837+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	142190129	sent	\N	2026-09-01 15:01:03.094519+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	170424279	sent	\N	2026-09-01 15:01:04.421972+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	210052469	failed	blocked the bot	2026-09-01 15:01:05.732053+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	215512576	sent	\N	2026-09-01 15:01:06.944451+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	217642167	sent	\N	2026-09-01 15:01:08.142874+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	220932098	sent	\N	2026-09-01 15:01:09.395127+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	229866794	sent	\N	2026-09-01 15:01:10.676205+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	242699402	sent	\N	2026-09-01 15:01:11.797805+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	252963859	sent	\N	2026-09-01 15:01:12.938758+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	272687906	sent	\N	2026-09-01 15:01:14.080332+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	284352897	sent	\N	2026-09-01 15:01:15.216032+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	334378941	sent	\N	2026-09-01 15:01:16.335196+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	342257832	failed	blocked the bot	2026-09-01 15:01:17.443069+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	352344391	sent	\N	2026-09-01 15:01:18.547709+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	428503959	sent	\N	2026-09-01 15:01:19.738025+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	453275682	sent	\N	2026-09-01 15:01:20.864975+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	459617908	failed	blocked the bot	2026-09-01 15:01:21.960876+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	565855709	sent	\N	2026-09-01 15:01:23.079564+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	586765569	sent	\N	2026-09-01 15:01:24.190739+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	706593119	sent	\N	2026-09-01 15:01:25.367373+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	764886234	sent	\N	2026-09-01 15:01:26.532206+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	869487858	sent	\N	2026-09-01 15:01:27.798811+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	940774022	sent	\N	2026-09-01 15:01:28.988524+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	982576023	sent	\N	2026-09-01 15:01:30.717127+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	1036595048	sent	\N	2026-09-01 15:01:31.868791+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	1276268856	sent	\N	2026-09-01 15:01:33.030904+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	1556563048	failed	blocked the bot	2026-09-01 15:01:34.245234+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	5559516986	sent	\N	2026-09-01 15:01:35.689278+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	6179488801	sent	\N	2026-09-01 15:01:36.800382+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	6264749288	sent	\N	2026-09-01 15:01:37.911321+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	8243862762	failed	blocked the bot	2026-09-01 15:01:39.383706+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	8357233221	sent	\N	2026-09-01 15:01:40.737799+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	8359904386	sent	\N	2026-09-01 15:01:41.862542+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	8570682718	sent	\N	2026-09-01 15:01:43.044535+00
event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	8896834648	sent	\N	2026-09-01 15:01:44.188+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	1022184	sent	\N	2026-09-02 16:43:12.351399+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	23520120	sent	\N	2026-09-02 16:43:13.768808+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	38557196	sent	\N	2026-09-02 16:43:15.016711+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	68913625	sent	\N	2026-09-02 16:43:16.398849+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	105172340	sent	\N	2026-09-02 16:43:17.476568+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	134224325	sent	\N	2026-09-02 16:43:18.572447+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	142190129	sent	\N	2026-09-02 16:43:19.649138+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	170424279	sent	\N	2026-09-02 16:43:20.734366+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	210052469	failed	blocked the bot	2026-09-02 16:43:22.028086+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	215512576	sent	\N	2026-09-02 16:43:23.127074+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	217642167	sent	\N	2026-09-02 16:43:24.226768+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	220932098	sent	\N	2026-09-02 16:43:25.319193+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	229866794	sent	\N	2026-09-02 16:43:26.620543+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	242699402	sent	\N	2026-09-02 16:43:27.717062+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	252963859	sent	\N	2026-09-02 16:43:28.822512+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	272687906	sent	\N	2026-09-02 16:43:30.13726+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	284352897	sent	\N	2026-09-02 16:43:31.223087+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	334378941	sent	\N	2026-09-02 16:43:32.288745+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	342257832	failed	blocked the bot	2026-09-02 16:43:33.334935+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	352344391	sent	\N	2026-09-02 16:43:34.413956+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	428503959	sent	\N	2026-09-02 16:43:35.549308+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	453275682	sent	\N	2026-09-02 16:43:36.634886+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	459617908	failed	blocked the bot	2026-09-02 16:43:37.735595+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	565855709	sent	\N	2026-09-02 16:43:38.813042+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	586765569	sent	\N	2026-09-02 16:43:39.933335+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	706593119	sent	\N	2026-09-02 16:43:41.006238+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	764886234	sent	\N	2026-09-02 16:43:42.118736+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	869487858	sent	\N	2026-09-02 16:43:43.269679+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	940774022	sent	\N	2026-09-02 16:43:44.355453+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	982576023	sent	\N	2026-09-02 16:43:45.450812+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	1036595048	sent	\N	2026-09-02 16:43:46.588756+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	1059072621	failed	blocked the bot	2026-09-02 16:43:47.645486+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	1276268856	sent	\N	2026-09-02 16:43:48.945414+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	1556563048	failed	blocked the bot	2026-09-02 16:43:49.994363+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	6264749288	sent	\N	2026-09-02 16:43:53.387318+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	8359904386	sent	\N	2026-09-02 16:43:57.687111+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	5559516986	sent	\N	2026-09-02 16:43:51.10985+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	8106042855	sent	\N	2026-09-02 16:43:54.462553+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	8570682718	sent	\N	2026-09-02 16:43:58.964535+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	6179488801	sent	\N	2026-09-02 16:43:52.218443+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	8357233221	sent	\N	2026-09-02 16:43:56.628091+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	8896834648	sent	\N	2026-09-02 16:44:01.097287+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	8243862762	failed	blocked the bot	2026-09-02 16:43:55.554567+00
event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	8684261566	sent	\N	2026-09-02 16:44:00.01784+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	1022184	sent	\N	2026-09-03 13:58:41.041157+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	23520120	sent	\N	2026-09-03 13:58:42.486007+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	38557196	sent	\N	2026-09-03 13:58:43.88306+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	68913625	sent	\N	2026-09-03 13:58:45.488991+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	105172340	sent	\N	2026-09-03 13:58:46.990953+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	134224325	sent	\N	2026-09-03 13:58:48.455992+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	142190129	sent	\N	2026-09-03 13:58:49.65579+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	170424279	sent	\N	2026-09-03 13:58:50.867072+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	210052469	failed	blocked the bot	2026-09-03 13:58:52.068322+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	215512576	sent	\N	2026-09-03 13:58:53.300876+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	217642167	sent	\N	2026-09-03 13:58:54.550703+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	220932098	sent	\N	2026-09-03 13:58:55.787241+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	229866794	sent	\N	2026-09-03 13:58:57.037922+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	242699402	sent	\N	2026-09-03 13:58:58.320838+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	252963859	sent	\N	2026-09-03 13:58:59.866993+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	284352897	sent	\N	2026-09-03 13:59:01.200753+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	334378941	sent	\N	2026-09-03 13:59:02.482139+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	342257832	failed	blocked the bot	2026-09-03 13:59:03.70361+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	352344391	sent	\N	2026-09-03 13:59:04.915004+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	428503959	sent	\N	2026-09-03 13:59:06.166731+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	453275682	sent	\N	2026-09-03 13:59:07.883041+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	459617908	failed	blocked the bot	2026-09-03 13:59:09.065473+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	565855709	sent	\N	2026-09-03 13:59:10.430852+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	586765569	sent	\N	2026-09-03 13:59:11.627185+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	706593119	sent	\N	2026-09-03 13:59:12.783081+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	764886234	sent	\N	2026-09-03 13:59:13.959622+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	869487858	failed	blocked the bot	2026-09-03 13:59:15.097825+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	940774022	sent	\N	2026-09-03 13:59:16.294937+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	982576023	sent	\N	2026-09-03 13:59:17.515917+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	1005085602	sent	\N	2026-09-03 13:59:18.678946+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	1036595048	sent	\N	2026-09-03 13:59:19.864372+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	1059072621	failed	blocked the bot	2026-09-03 13:59:21.013366+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	1276268856	sent	\N	2026-09-03 13:59:22.680177+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	1556563048	failed	blocked the bot	2026-09-03 13:59:23.837027+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	5559516986	sent	\N	2026-09-03 13:59:25.408867+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	6179488801	sent	\N	2026-09-03 13:59:27.142577+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	6264749288	sent	\N	2026-09-03 13:59:28.30746+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	8106042855	sent	\N	2026-09-03 13:59:29.482012+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	8243862762	failed	blocked the bot	2026-09-03 13:59:30.603502+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	8357233221	sent	\N	2026-09-03 13:59:31.72344+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	8359904386	sent	\N	2026-09-03 13:59:32.838408+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	8570682718	sent	\N	2026-09-03 13:59:34.037003+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	8684261566	sent	\N	2026-09-03 13:59:35.198104+00
event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	8896834648	sent	\N	2026-09-03 13:59:36.386052+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	1022184	sent	\N	2026-09-05 09:51:08.559156+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	23520120	sent	\N	2026-09-05 09:51:09.86238+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	38557196	sent	\N	2026-09-05 09:51:10.929805+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	68913625	sent	\N	2026-09-05 09:51:12.031874+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	105172340	sent	\N	2026-09-05 09:51:13.148156+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	134224325	sent	\N	2026-09-05 09:51:14.25+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	142190129	sent	\N	2026-09-05 09:51:15.320122+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	170424279	sent	\N	2026-09-05 09:51:16.399566+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	210052469	failed	blocked the bot	2026-09-05 09:51:17.436287+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	215512576	sent	\N	2026-09-05 09:51:18.567761+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	217642167	sent	\N	2026-09-05 09:51:19.654427+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	220932098	sent	\N	2026-09-05 09:51:21.096202+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	229866794	sent	\N	2026-09-05 09:51:22.200647+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	242699402	sent	\N	2026-09-05 09:51:23.279967+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	252963859	sent	\N	2026-09-05 09:51:24.401492+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	284352897	sent	\N	2026-09-05 09:51:25.489335+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	334378941	sent	\N	2026-09-05 09:51:26.664651+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	342257832	failed	blocked the bot	2026-09-05 09:51:27.70462+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	352344391	sent	\N	2026-09-05 09:51:28.764501+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	428503959	sent	\N	2026-09-05 09:51:29.898025+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	453275682	sent	\N	2026-09-05 09:51:31.003246+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	459617908	failed	blocked the bot	2026-09-05 09:51:32.044352+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	565855709	sent	\N	2026-09-05 09:51:33.140869+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	586765569	sent	\N	2026-09-05 09:51:34.212454+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	688934363	sent	\N	2026-09-05 09:51:35.312472+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	706593119	sent	\N	2026-09-05 09:51:36.379636+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	764886234	sent	\N	2026-09-05 09:51:37.492971+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	869487858	failed	blocked the bot	2026-09-05 09:51:38.554823+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	940774022	failed	blocked the bot	2026-09-05 09:51:39.595161+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	982576023	sent	\N	2026-09-05 09:51:40.652429+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	1005085602	sent	\N	2026-09-05 09:51:41.726802+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	1036595048	sent	\N	2026-09-05 09:51:42.793821+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	1059072621	failed	blocked the bot	2026-09-05 09:51:43.869947+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	1276268856	sent	\N	2026-09-05 09:51:45.123243+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	5559516986	sent	\N	2026-09-05 09:51:47.262188+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	8243862762	failed	blocked the bot	2026-09-05 09:51:54.417411+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	1556563048	failed	blocked the bot	2026-09-05 09:51:46.197156+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	6179488801	sent	\N	2026-09-05 09:51:49.443143+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	6264749288	sent	\N	2026-09-05 09:51:52.117429+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	8106042855	sent	\N	2026-09-05 09:51:53.369351+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	8359904386	sent	\N	2026-09-05 09:51:55.46924+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	8570682718	sent	\N	2026-09-05 09:51:56.537278+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	8684261566	sent	\N	2026-09-05 09:51:57.649091+00
event:cc4afa94-2e57-4384-8c02-a76d3e016875	8896834648	sent	\N	2026-09-05 09:51:58.755596+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	1022184	sent	\N	2026-09-09 19:31:40.964656+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	2470029	sent	\N	2026-09-09 19:31:42.237715+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	23520120	sent	\N	2026-09-09 19:31:43.749042+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	38557196	sent	\N	2026-09-09 19:31:45.137454+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	68913625	sent	\N	2026-09-09 19:31:46.297291+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	103850635	sent	\N	2026-09-09 19:31:47.69099+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	105172340	sent	\N	2026-09-09 19:31:48.813422+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	134224325	sent	\N	2026-09-09 19:31:49.924115+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	142190129	sent	\N	2026-09-09 19:31:51.525317+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	170424279	sent	\N	2026-09-09 19:31:52.636105+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	210052469	failed	blocked the bot	2026-09-09 19:31:53.672977+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	215512576	sent	\N	2026-09-09 19:31:54.776683+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	217642167	sent	\N	2026-09-09 19:31:56.058988+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	220932098	sent	\N	2026-09-09 19:31:57.17723+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	229866794	sent	\N	2026-09-09 19:31:58.293758+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	242699402	sent	\N	2026-09-09 19:31:59.391221+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	252963859	sent	\N	2026-09-09 19:32:00.507347+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	284352897	sent	\N	2026-09-09 19:32:01.718199+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	334378941	sent	\N	2026-09-09 19:32:02.943905+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	342257832	failed	blocked the bot	2026-09-09 19:32:10.824017+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	352344391	sent	\N	2026-09-09 19:32:11.902696+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	428503959	failed	blocked the bot	2026-09-09 19:32:12.953047+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	435495928	sent	\N	2026-09-09 19:32:14.044145+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	453275682	sent	\N	2026-09-09 19:32:15.151389+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	459617908	failed	blocked the bot	2026-09-09 19:32:16.591964+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	565855709	sent	\N	2026-09-09 19:32:17.794756+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	586765569	sent	\N	2026-09-09 19:32:18.887585+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	688934363	sent	\N	2026-09-09 19:32:20.075932+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	706593119	sent	\N	2026-09-09 19:32:21.171106+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	764886234	sent	\N	2026-09-09 19:32:22.3123+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	869487858	failed	blocked the bot	2026-09-09 19:32:23.706624+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	940774022	failed	blocked the bot	2026-09-09 19:32:24.753435+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	982576023	sent	\N	2026-09-09 19:32:26.193712+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	1005085602	sent	\N	2026-09-09 19:32:27.267557+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	1036595048	sent	\N	2026-09-09 19:32:28.362452+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	1059072621	failed	blocked the bot	2026-09-09 19:32:29.396745+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	1276268856	sent	\N	2026-09-09 19:32:30.483656+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	1556563048	failed	blocked the bot	2026-09-09 19:32:31.517983+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	1697882482	sent	\N	2026-09-09 19:32:32.622201+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	5559516986	sent	\N	2026-09-09 19:32:33.700548+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	6179488801	sent	\N	2026-09-09 19:32:34.818892+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	6264749288	sent	\N	2026-09-09 19:32:35.973342+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	6571881707	sent	\N	2026-09-09 19:32:37.059259+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	8106042855	sent	\N	2026-09-09 19:32:38.149685+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	8243862762	failed	blocked the bot	2026-09-09 19:32:39.19395+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	8359904386	sent	\N	2026-09-09 19:32:40.281766+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	8570682718	sent	\N	2026-09-09 19:32:41.395679+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	8684261566	sent	\N	2026-09-09 19:32:42.47297+00
event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	8896834648	sent	\N	2026-09-09 19:32:43.573249+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	1022184	sent	\N	2026-09-11 08:39:58.506768+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	2470029	sent	\N	2026-09-11 08:40:00.311313+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	23520120	sent	\N	2026-09-11 08:40:01.859229+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	38557196	sent	\N	2026-09-11 08:40:03.796041+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	68913625	sent	\N	2026-09-11 08:40:05.327063+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	103850635	sent	\N	2026-09-11 08:40:06.435652+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	105172340	sent	\N	2026-09-11 08:40:08.128084+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	134224325	sent	\N	2026-09-11 08:40:09.345628+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	142190129	sent	\N	2026-09-11 08:40:10.489971+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	170424279	sent	\N	2026-09-11 08:40:11.588654+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	210052469	failed	blocked the bot	2026-09-11 08:40:12.667565+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	215512576	failed	blocked the bot	2026-09-11 08:40:13.734883+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	217642167	sent	\N	2026-09-11 08:40:15.057937+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	220932098	sent	\N	2026-09-11 08:40:16.243485+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	229866794	sent	\N	2026-09-11 08:40:17.392702+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	242699402	sent	\N	2026-09-11 08:40:18.500867+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	252963859	sent	\N	2026-09-11 08:40:19.648035+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	284352897	sent	\N	2026-09-11 08:40:20.926526+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	334378941	sent	\N	2026-09-11 08:40:21.999023+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	342257832	failed	blocked the bot	2026-09-11 08:40:23.06727+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	352344391	sent	\N	2026-09-11 08:40:24.175176+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	428503959	failed	blocked the bot	2026-09-11 08:40:25.234009+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	435495928	sent	\N	2026-09-11 08:40:26.343492+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	688934363	sent	\N	2026-09-11 08:40:31.810094+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	982576023	sent	\N	2026-09-11 08:40:37.484686+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	8570682718	sent	\N	2026-09-11 08:40:54.602196+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	453275682	sent	\N	2026-09-11 08:40:27.463478+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	706593119	sent	\N	2026-09-11 08:40:33.156959+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	1276268856	sent	\N	2026-09-11 08:40:43.443002+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	8106042855	sent	\N	2026-09-11 08:40:51.136337+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	8896834648	sent	\N	2026-09-11 08:40:56.824509+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	459617908	failed	blocked the bot	2026-09-11 08:40:28.531371+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	764886234	sent	\N	2026-09-11 08:40:34.26767+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	6179488801	sent	\N	2026-09-11 08:40:47.741905+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	565855709	sent	\N	2026-09-11 08:40:29.634815+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	869487858	failed	blocked the bot	2026-09-11 08:40:35.329039+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	1556563048	failed	blocked the bot	2026-09-11 08:40:44.502955+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	5559516986	sent	\N	2026-09-11 08:40:46.650002+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	586765569	sent	\N	2026-09-11 08:40:30.72425+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	940774022	failed	blocked the bot	2026-09-11 08:40:36.388755+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	1005085602	sent	\N	2026-09-11 08:40:39.67884+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	1036595048	sent	\N	2026-09-11 08:40:40.961144+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	1059072621	failed	blocked the bot	2026-09-11 08:40:42.372566+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	1697882482	failed	blocked the bot	2026-09-11 08:40:45.561226+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	6264749288	sent	\N	2026-09-11 08:40:48.823723+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	6571881707	sent	\N	2026-09-11 08:40:50.038811+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	8243862762	failed	blocked the bot	2026-09-11 08:40:52.391482+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	8359904386	sent	\N	2026-09-11 08:40:53.532818+00
event_soon:491423b4-0791-4041-858e-3fb9c9327493	8684261566	sent	\N	2026-09-11 08:40:55.672745+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	1022184	sent	\N	2026-10-04 12:43:29.723646+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	2470029	sent	\N	2026-10-04 12:43:31.590881+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	23520120	sent	\N	2026-10-04 12:43:33.017242+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	36445446	sent	\N	2026-10-04 12:43:34.413082+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	38557196	failed	blocked the bot	2026-10-04 12:43:35.802773+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	68913625	sent	\N	2026-10-04 12:43:37.226619+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	90197648	sent	\N	2026-10-04 12:43:38.577283+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	103850635	sent	\N	2026-10-04 12:43:39.797897+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	105172340	sent	\N	2026-10-04 12:43:40.977234+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	134224325	sent	\N	2026-10-04 12:43:42.128399+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	142190129	sent	\N	2026-10-04 12:43:43.340564+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	170424279	sent	\N	2026-10-04 12:43:44.516109+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	205563889	sent	\N	2026-10-04 12:43:45.965177+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	210052469	failed	blocked the bot	2026-10-04 12:43:47.03792+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	215512576	failed	blocked the bot	2026-10-04 12:43:48.439718+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	217642167	sent	\N	2026-10-04 12:43:49.583191+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	220932098	sent	\N	2026-10-04 12:43:50.803047+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	229866794	sent	\N	2026-10-04 12:43:51.955093+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	242699402	sent	\N	2026-10-04 12:43:53.209185+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	252963859	sent	\N	2026-10-04 12:43:54.375223+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	284352897	sent	\N	2026-10-04 12:43:55.507185+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	334378941	sent	\N	2026-10-04 12:43:56.62139+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	342257832	failed	blocked the bot	2026-10-04 12:43:57.710931+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	352344391	sent	\N	2026-10-04 12:43:58.813183+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	428503959	failed	blocked the bot	2026-10-04 12:43:59.938008+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	435495928	sent	\N	2026-10-04 12:44:01.109735+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	453275682	sent	\N	2026-10-04 12:44:02.43065+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	459617908	failed	blocked the bot	2026-10-04 12:44:03.58345+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	479975306	sent	\N	2026-10-04 12:44:04.725344+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	559055602	sent	\N	2026-10-04 12:44:05.896093+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	565855709	sent	\N	2026-10-04 12:44:07.606457+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	572887829	sent	\N	2026-10-04 12:44:08.74726+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	586765569	sent	\N	2026-10-04 12:44:09.848711+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	609390306	sent	\N	2026-10-04 12:44:11.018193+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	635651868	sent	\N	2026-10-04 12:44:12.17481+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	688934363	sent	\N	2026-10-04 12:44:13.28467+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	706593119	sent	\N	2026-10-04 12:44:14.414875+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	764886234	sent	\N	2026-10-04 12:44:15.515302+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	830744943	sent	\N	2026-10-04 12:44:16.647115+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	940774022	failed	blocked the bot	2026-10-04 12:44:17.71723+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	982576023	sent	\N	2026-10-04 12:44:18.839026+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	1005085602	sent	\N	2026-10-04 12:44:20.029602+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	1036595048	sent	\N	2026-10-04 12:44:21.189976+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	1059072621	failed	blocked the bot	2026-10-04 12:44:22.296498+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	1108646417	sent	\N	2026-10-04 12:44:23.588998+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	1276268856	sent	\N	2026-10-04 12:44:24.74477+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	1329110173	sent	\N	2026-10-04 12:44:25.943665+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	1406693245	sent	\N	2026-10-04 12:44:27.0891+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	1416751909	sent	\N	2026-10-04 12:44:28.202605+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	1556563048	failed	blocked the bot	2026-10-04 12:44:29.316136+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	1697882482	failed	blocked the bot	2026-10-04 12:44:30.46021+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	5537051407	sent	\N	2026-10-04 12:44:31.6178+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	5559516986	sent	\N	2026-10-04 12:44:32.712478+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	5626590939	sent	\N	2026-10-04 12:44:33.849027+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	5879117743	sent	\N	2026-10-04 12:44:34.964022+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	6179488801	sent	\N	2026-10-04 12:44:36.068159+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	6264749288	sent	\N	2026-10-04 12:44:37.39093+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	7592200598	sent	\N	2026-10-04 12:44:39.582847+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	7619113218	sent	\N	2026-10-04 12:44:53.782953+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	7673883710	sent	\N	2026-10-04 12:44:54.986644+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	8016439369	sent	\N	2026-10-04 12:44:56.161407+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	8106042855	sent	\N	2026-10-04 12:44:57.307679+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	8243862762	failed	blocked the bot	2026-10-04 12:44:58.404858+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	8359904386	sent	\N	2026-10-04 12:45:00.451843+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	8570682718	sent	\N	2026-10-04 12:45:01.674935+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	8684261566	sent	\N	2026-10-04 12:45:02.973465+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	8778306858	sent	\N	2026-10-04 12:45:04.098644+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	8827038649	sent	\N	2026-10-04 12:45:05.21918+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	8896834648	sent	\N	2026-10-04 12:45:06.320744+00
event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	8994710774	sent	\N	2026-10-04 12:45:07.431153+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	1022184	sent	\N	2026-10-14 05:15:41.444755+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	2470029	failed	blocked the bot	2026-10-14 05:15:42.74091+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	23520120	sent	\N	2026-10-14 05:15:44.122397+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	36445446	sent	\N	2026-10-14 05:15:45.466265+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	38557196	failed	blocked the bot	2026-10-14 05:15:46.762441+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	68913625	sent	\N	2026-10-14 05:15:47.998486+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	90197648	sent	\N	2026-10-14 05:15:49.181079+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	103850635	sent	\N	2026-10-14 05:15:51.189668+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	105172340	sent	\N	2026-10-14 05:15:52.539056+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	134224325	sent	\N	2026-10-14 05:15:53.906309+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	142190129	sent	\N	2026-10-14 05:15:55.110875+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	170424279	sent	\N	2026-10-14 05:15:56.857088+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	205563889	sent	\N	2026-10-14 05:15:58.007302+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	210052469	failed	blocked the bot	2026-10-14 05:15:59.098925+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	215512576	failed	blocked the bot	2026-10-14 05:16:00.247594+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	217642167	sent	\N	2026-10-14 05:16:01.497845+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	220932098	sent	\N	2026-10-14 05:16:02.645506+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	229866794	sent	\N	2026-10-14 05:16:03.789045+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	242699402	sent	\N	2026-10-14 05:16:04.957614+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	252963859	sent	\N	2026-10-14 05:16:06.130429+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	284352897	sent	\N	2026-10-14 05:16:07.318484+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	334378941	sent	\N	2026-10-14 05:16:08.458522+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	342257832	failed	blocked the bot	2026-10-14 05:16:09.918489+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	352344391	sent	\N	2026-10-14 05:16:11.048678+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	417055688	sent	\N	2026-10-14 05:16:12.182353+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	428503959	failed	blocked the bot	2026-10-14 05:16:13.273008+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	435495928	sent	\N	2026-10-14 05:16:14.454519+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	453275682	sent	\N	2026-10-14 05:16:16.283013+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	459617908	failed	blocked the bot	2026-10-14 05:16:17.434005+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	468967673	sent	\N	2026-10-14 05:16:18.583935+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	479975306	sent	\N	2026-10-14 05:16:19.73307+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	559055602	sent	\N	2026-10-14 05:16:20.949449+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	565855709	sent	\N	2026-10-14 05:16:22.083171+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	572887829	sent	\N	2026-10-14 05:16:23.238737+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	586765569	sent	\N	2026-10-14 05:16:24.377124+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	609390306	sent	\N	2026-10-14 05:16:25.949738+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	635651868	sent	\N	2026-10-14 05:16:27.125259+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	688934363	sent	\N	2026-10-14 05:16:28.273978+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	706593119	sent	\N	2026-10-14 05:16:29.458429+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	764886234	sent	\N	2026-10-14 05:16:31.096476+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	830744943	sent	\N	2026-10-14 05:16:32.352582+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	940774022	failed	blocked the bot	2026-10-14 05:16:33.44545+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	982576023	sent	\N	2026-10-14 05:16:34.583498+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	1005085602	sent	\N	2026-10-14 05:16:36.223796+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	1036595048	sent	\N	2026-10-14 05:16:37.386758+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	1059072621	failed	blocked the bot	2026-10-14 05:16:38.523732+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	1108646417	sent	\N	2026-10-14 05:16:39.665245+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	1276268856	sent	\N	2026-10-14 05:16:40.924707+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	1329110173	sent	\N	2026-10-14 05:16:42.062369+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	1406693245	sent	\N	2026-10-14 05:16:43.236483+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	1416751909	sent	\N	2026-10-14 05:16:44.60388+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	1556563048	failed	blocked the bot	2026-10-14 05:16:45.83351+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	1697882482	failed	blocked the bot	2026-10-14 05:16:46.993791+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	5537051407	sent	\N	2026-10-14 05:16:48.226137+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	5559516986	failed	blocked the bot	2026-10-14 05:16:49.34516+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	5626590939	sent	\N	2026-10-14 05:16:50.745714+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	5879117743	sent	\N	2026-10-14 05:16:51.942127+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	5976826667	sent	\N	2026-10-14 05:16:53.074667+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	6179488801	sent	\N	2026-10-14 05:16:54.249444+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	6264749288	sent	\N	2026-10-14 05:16:55.378116+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	7592200598	sent	\N	2026-10-14 05:16:56.528647+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	7619113218	sent	\N	2026-10-14 05:16:57.668089+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	7673883710	sent	\N	2026-10-14 05:16:58.830341+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	8016439369	sent	\N	2026-10-14 05:16:59.992297+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	8106042855	sent	\N	2026-10-14 05:17:01.182017+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	8243862762	failed	blocked the bot	2026-10-14 05:17:02.281432+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	8359904386	sent	\N	2026-10-14 05:17:03.406156+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	8570682718	sent	\N	2026-10-14 05:17:04.598781+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	8684261566	sent	\N	2026-10-14 05:17:06.980124+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	8778306858	sent	\N	2026-10-14 05:17:08.141521+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	8827038649	sent	\N	2026-10-14 05:17:09.297721+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	8886835967	sent	\N	2026-10-14 05:17:10.44484+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	8896834648	sent	\N	2026-10-14 05:17:11.574755+00
event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	8994710774	sent	\N	2026-10-14 05:17:13.144049+00
\.


--
-- Data for Name: promo_muted; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.promo_muted (telegram_id, muted_at) FROM stdin;
88675577	2026-08-24 08:36:37.226342+00
8420420131	2026-08-27 16:36:16.831051+00
272687906	2026-09-02 17:16:18.684211+00
8357233221	2026-09-03 23:37:24.56766+00
6571881707	2026-09-11 08:56:32.507118+00
869487858	2026-09-18 10:33:51.166708+00
\.


--
-- Data for Name: promo_posts; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.promo_posts (id, dedup_key, kind, subject_id, subject_name, body, source, drafted_at, published_at, published_by, link_payload, image_url) FROM stdin;
1327a7db-7283-4cca-ba1a-6c9fee1360de	event_soon:37f4ed6f-5702-4fd7-860c-542f3364ae81	event_soon	37f4ed6f-5702-4fd7-860c-542f3364ae81	🎬 SECRET MOVIE NIGHT 🍿	⏰ Уже завтра — 🎬 SECRET MOVIE NIGHT 🍿\n20:00\nОсталось мест: 10.	fallback	2026-08-19 15:33:53.078315+00	\N	\N	\N	\N
04c11b60-4caf-4470-ab0c-39afca774bde	event_soon:e083ba02-3ab0-46ec-a5c0-39261ca47d67	event_soon	e083ba02-3ab0-46ec-a5c0-39261ca47d67	CANNABIS SOMMELIER NIGHT 🌿	⏰ Уже завтра — CANNABIS SOMMELIER NIGHT 🌿\n19:30 – 23:00\nОсталось мест: 9.	fallback	2026-08-20 12:39:02.036481+00	\N	\N	\N	\N
8ed62aba-2b5f-4451-9017-ee434a01675d	event_soon:5bc1d2f4-48e1-423d-9380-12b841eccba9	event_soon	5bc1d2f4-48e1-423d-9380-12b841eccba9	HOT DOG & LIVE JAM NIGHT 🌭🎸	⏰ Уже завтра — HOT DOG & LIVE JAM NIGHT 🌭🎸\n17:00\nОсталось мест: 20.	fallback	2026-08-21 10:09:02.056012+00	\N	\N	\N	\N
7aedcd67-8aae-4082-95a1-361ad7218d70	event:11bd5cc1-287a-494a-aacf-c951aa568281	event	11bd5cc1-287a-494a-aacf-c951aa568281	⚽ FIFA CHAMPIONSHIP NIGHT 🎮🏆	📅 Новое мероприятие — ⚽ FIFA CHAMPIONSHIP NIGHT 🎮🏆\n\nМеста можно занять заранее.	fallback	2026-08-21 10:09:05.490205+00	\N	\N	\N	\N
dddf257d-d037-42f6-9dd3-185a41f0c1a7	event_soon:ebe31e1d-825c-4eb3-95d9-8473d8d981e7	event_soon	ebe31e1d-825c-4eb3-95d9-8473d8d981e7	ACTIVE DAY — BODY • BREATH • MIND 🏃‍♂️🧘‍♀️🧊	⏰ Уже завтра — ACTIVE DAY — BODY • BREATH • MIND 🏃‍♂️🧘‍♀️🧊\n09:00 – 12:00\nОсталось мест: 9.	fallback	2026-08-24 02:07:27.435352+00	\N	\N	p_event_ebe31e1d-825c-4eb3-95d9-8473d8d981e7__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/c968c51b.png
aab0bd43-0735-430b-88d7-4773560a1f56	event_soon:d4390adb-bf42-4bb2-b8e7-9c74f141afbf	event_soon	d4390adb-bf42-4bb2-b8e7-9c74f141afbf	ENGLISH CLUB — GROUP CLASS	⏰ Уже завтра — ENGLISH CLUB — GROUP CLASS\n15:00 – 16:20\nОсталось мест: 19.	fallback	2026-08-24 08:07:27.44913+00	2026-08-24 08:18:45.178715+00	8420420131	p_event_d4390adb-bf42-4bb2-b8e7-9c74f141afbf__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/650c9433.png
6059f3a0-ec2a-47c2-ad6f-b1299e7a49f3	event:5422d56d-26b7-4c07-80d1-058cfc637392	event	5422d56d-26b7-4c07-80d1-058cfc637392	🌿 CANNABIS SOMMELIER NIGHT	📅 Новое мероприятие — 🌿 CANNABIS SOMMELIER NIGHT\n\nМеста можно занять заранее.	fallback	2026-08-24 08:37:27.463435+00	\N	\N	p_event_5422d56d-26b7-4c07-80d1-058cfc637392__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/2e566a57.png
07351713-c952-4865-975f-4eea6927c552	event:5fb00ab0-9d4f-483a-b02f-26739610a7e6	event	5fb00ab0-9d4f-483a-b02f-26739610a7e6	🎬 SECRET COMEDY — MOVIE NIGHT 🍿	📅 Новое мероприятие — 🎬 SECRET COMEDY — MOVIE NIGHT 🍿\n\nМеста можно занять заранее.	fallback	2026-08-24 08:37:30.528203+00	\N	\N	p_event_5fb00ab0-9d4f-483a-b02f-26739610a7e6__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/d104b832.png
a0efbfb6-00de-4fc7-baf3-4f2948c9e823	event:a9ea28fb-0d56-4b28-a4e9-b01bc20ba9a5	event	a9ea28fb-0d56-4b28-a4e9-b01bc20ba9a5	🔥 BBQ COMMUNITY PARTY 🔥	📅 Новое мероприятие — 🔥 BBQ COMMUNITY PARTY 🔥\n\nМеста можно занять заранее.	fallback	2026-08-24 09:52:27.454296+00	\N	\N	p_event_a9ea28fb-0d56-4b28-a4e9-b01bc20ba9a5__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/f99b21af.png
de576b98-13a6-4250-8f6f-d5d101eaa2a1	event:f340ff84-1e86-4b38-8a4f-f2468398b05e	event	f340ff84-1e86-4b38-8a4f-f2468398b05e	🎂 ARM’S BIRTHDAY PARTY 🎉🔥	📅 Новое мероприятие — 🎂 ARM’S BIRTHDAY PARTY 🎉🔥\n\nМеста можно занять заранее.	fallback	2026-08-24 10:07:27.459568+00	\N	\N	p_event_f340ff84-1e86-4b38-8a4f-f2468398b05e__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/0ab99c57.png
e655c0bb-6377-467a-b338-cdd0addd7a4e	event_soon:11bd5cc1-287a-494a-aacf-c951aa568281	event_soon	11bd5cc1-287a-494a-aacf-c951aa568281	⚽ FIFA CHAMPIONSHIP NIGHT 🎮🏆	⏰ Уже завтра — ⚽ FIFA CHAMPIONSHIP NIGHT 🎮🏆\n20:00\nОсталось мест: 6.	fallback	2026-08-25 13:07:27.457374+00	\N	\N	p_event_11bd5cc1-287a-494a-aacf-c951aa568281__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/f21c9649.png
bb13c40d-f005-4a02-b554-2fe4c7cfde89	event:e26eb423-4c96-4e23-a74b-8570eb913fe3	event	e26eb423-4c96-4e23-a74b-8570eb913fe3	🥊 UFC CHAMPIONSHIP NIGHT 🏆	📅 Новое мероприятие — 🥊 UFC CHAMPIONSHIP NIGHT 🏆\n\nМеста можно занять заранее.	fallback	2026-08-25 13:52:27.44991+00	\N	\N	p_event_e26eb423-4c96-4e23-a74b-8570eb913fe3__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/4b3ff719.png
97427e33-61d0-4d04-8bed-097a7b71daf4	event_soon:5fb00ab0-9d4f-483a-b02f-26739610a7e6	event_soon	5fb00ab0-9d4f-483a-b02f-26739610a7e6	🎬 SECRET COMEDY — MOVIE NIGHT 🍿	⏰ Уже завтра — 🎬 SECRET COMEDY — MOVIE NIGHT 🍿\n20:00\nОсталось мест: 20.	fallback	2026-08-26 13:11:24.09087+00	\N	\N	p_event_5fb00ab0-9d4f-483a-b02f-26739610a7e6__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/d104b832.png
e143a9fd-42b8-453b-98e1-5ca46360639e	strain:a0bbb056-dc44-4b3f-bc87-f0756fb0cf48	strain	a0bbb056-dc44-4b3f-bc87-f0756fb0cf48	SNOW CAP X MIMOSA	🌿 Новинка в меню — SNOW CAP X MIMOSA\n\nУже доступен к заказу.	fallback	2026-08-26 15:56:24.061963+00	\N	\N	p_strain_a0bbb056-dc44-4b3f-bc87-f0756fb0cf48__promo_strain	https://bucket-production-0ae7.up.railway.app/media/uploads/743b3650.png
4316525b-483f-4cfa-b52d-217e38a525b2	strain:502beb0f-c326-4107-ad96-8773c21b846e	strain	502beb0f-c326-4107-ad96-8773c21b846e	🍬 RUNTZ × LAYER CAKE	🌿 Новинка в меню — 🍬 RUNTZ × LAYER CAKE\n\nУже доступен к заказу.	fallback	2026-08-26 15:26:24.038476+00	2026-08-26 15:27:32.467335+00	144022504	p_strain_502beb0f-c326-4107-ad96-8773c21b846e__promo_strain	https://bucket-production-0ae7.up.railway.app/media/uploads/1d9d9c6d.png
9055c0c4-047a-4073-8e72-654ef0ca4a35	event:64bfc4b6-b712-4084-af34-923a5fd9393e	event	64bfc4b6-b712-4084-af34-923a5fd9393e	🎋 BAMBOO PARTY × WOODY WEEDPECKER 🔥	📅 Новое мероприятие — 🎋 BAMBOO PARTY × WOODY WEEDPECKER 🔥\n\nМеста можно занять заранее.	fallback	2026-08-27 09:41:24.227439+00	\N	\N	p_event_64bfc4b6-b712-4084-af34-923a5fd9393e__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/b46016c2.png
1b2d7442-6884-4464-8786-d7962e4cf79c	event:cfef0016-e991-44ad-abd8-26d4ca12180f	event	cfef0016-e991-44ad-abd8-26d4ca12180f	⚽ FIFA CHAMPIONSHIP NIGHT 🎮🏆	📅 Новое мероприятие — ⚽ FIFA CHAMPIONSHIP NIGHT 🎮🏆\n\nМеста можно занять заранее.	fallback	2026-08-27 09:56:24.065682+00	\N	\N	p_event_cfef0016-e991-44ad-abd8-26d4ca12180f__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/c37f325c.png
f05c61d5-ca7f-427d-be14-113e4d289f39	event:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	event	37c0acc5-987d-49a8-a3e1-ee2b9b22510e	ENGLISH GROUP CLASS	📅 Новое мероприятие — ENGLISH GROUP CLASS\n\nМеста можно занять заранее.	fallback	2026-08-27 10:11:24.274456+00	\N	\N	p_event_37c0acc5-987d-49a8-a3e1-ee2b9b22510e__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/efc40659.png
05620be6-ae78-43f9-bb7d-95788469b1dd	event_soon:5422d56d-26b7-4c07-80d1-058cfc637392	event_soon	5422d56d-26b7-4c07-80d1-058cfc637392	🌿 CANNABIS SOMMELIER NIGHT	⏰ Уже завтра — 🌿 CANNABIS SOMMELIER NIGHT\n20:00\nОсталось мест: 11.	fallback	2026-08-27 13:13:48.008514+00	\N	\N	p_event_5422d56d-26b7-4c07-80d1-058cfc637392__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/2e566a57.png
5c97cc1a-49bc-45df-8e11-eeb6bbe1158a	event_soon:a9ea28fb-0d56-4b28-a4e9-b01bc20ba9a5	event_soon	a9ea28fb-0d56-4b28-a4e9-b01bc20ba9a5	🔥 BBQ COMMUNITY PARTY 🔥	⏰ Уже завтра — 🔥 BBQ COMMUNITY PARTY 🔥\n18:00\nОсталось мест: 20.	fallback	2026-08-28 11:00:28.939819+00	\N	\N	p_event_a9ea28fb-0d56-4b28-a4e9-b01bc20ba9a5__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/f99b21af.png
fea7276e-89e2-41e6-a70e-bdda9bd6838e	event_soon:64bfc4b6-b712-4084-af34-923a5fd9393e	event_soon	64bfc4b6-b712-4084-af34-923a5fd9393e	🎋 BAMBOO PARTY × WOODY WEEDPECKER 🔥	⏰ Уже завтра — 🎋 BAMBOO PARTY × WOODY WEEDPECKER 🔥\n16:20	fallback	2026-08-29 09:30:28.762276+00	\N	\N	p_event_64bfc4b6-b712-4084-af34-923a5fd9393e__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/b46016c2.png
32b8c905-de53-451b-a8df-f03d1f097ca7	event_soon:f340ff84-1e86-4b38-8a4f-f2468398b05e	event_soon	f340ff84-1e86-4b38-8a4f-f2468398b05e	🎂 ARM’S BIRTHDAY PARTY 🎉🔥	⏰ Уже завтра — 🎂 ARM’S BIRTHDAY PARTY 🎉🔥\n16:20\nОсталось мест: 30.	fallback	2026-08-30 09:30:25.909891+00	\N	\N	p_event_f340ff84-1e86-4b38-8a4f-f2468398b05e__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/0ab99c57.png
de62d0c3-de83-44ce-8709-7226fa5a22ee	event:aca5a7e1-c840-4a6e-a472-6a8796a4012c	event	aca5a7e1-c840-4a6e-a472-6a8796a4012c	WOODY WEEDPECKER × BAMBOO PARTY	📅 Новое мероприятие — WOODY WEEDPECKER × BAMBOO PARTY\n\nМеста можно занять заранее.	fallback	2026-09-04 13:02:00.698942+00	\N	\N	p_event_aca5a7e1-c840-4a6e-a472-6a8796a4012c__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/1b620cba.png
402fc9a3-e91c-4f84-8e86-24aecccb79ad	event_soon:37c0acc5-987d-49a8-a3e1-ee2b9b22510e	event_soon	37c0acc5-987d-49a8-a3e1-ee2b9b22510e	ENGLISH GROUP CLASS	⏰ Уже завтра — ENGLISH GROUP CLASS\n15:00\nОсталось мест: 19.	fallback	2026-08-31 08:00:28.665292+00	2026-08-31 15:22:52.851917+00	144022504	p_event_37c0acc5-987d-49a8-a3e1-ee2b9b22510e__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/efc40659.png
8aa4849b-3e75-4be1-afe6-2f4a823fd9f9	event:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	event	22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	🌿 CANNABIS SOMMELIER NIGHT — NEW STRAINS	📅 Новое мероприятие — 🌿 CANNABIS SOMMELIER NIGHT — NEW STRAINS\n\nМеста можно занять заранее.	fallback	2026-08-31 16:45:27.64445+00	\N	\N	p_event_22a4d275-4cc0-49fa-b166-8c2d8f8dca6f__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/2c4bb4c8.png
9845caae-f215-4dd3-86ba-2b29fa7f03f7	event_soon:22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	event_soon	22a4d275-4cc0-49fa-b166-8c2d8f8dca6f	🌿 CANNABIS SOMMELIER NIGHT — NEW STRAINS	⏰ Уже завтра — 🌿 CANNABIS SOMMELIER NIGHT — NEW STRAINS\n20:00 – 22:36\nОсталось мест: 19.	fallback	2026-09-03 13:00:26.884061+00	2026-09-03 13:58:39.081563+00	144022504	p_event_22a4d275-4cc0-49fa-b166-8c2d8f8dca6f__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/2c4bb4c8.png
42fa67a6-aca1-40fb-8f15-9513086086bb	event_soon:e26eb423-4c96-4e23-a74b-8570eb913fe3	event_soon	e26eb423-4c96-4e23-a74b-8570eb913fe3	🥊 UFC CHAMPIONSHIP NIGHT 🏆	⏰ Уже завтра — 🥊 UFC CHAMPIONSHIP NIGHT 🏆\n20:00\nОсталось мест: 18.	fallback	2026-09-01 13:00:27.979219+00	2026-09-01 15:00:52.940136+00	144022504	p_event_e26eb423-4c96-4e23-a74b-8570eb913fe3__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/4b3ff719.png
57e498a1-930c-4be8-81b3-f1f93f1854fd	event_soon:cfef0016-e991-44ad-abd8-26d4ca12180f	event_soon	cfef0016-e991-44ad-abd8-26d4ca12180f	⚽ FIFA CHAMPIONSHIP NIGHT 🎮🏆	⏰ Уже завтра — ⚽ FIFA CHAMPIONSHIP NIGHT 🎮🏆\n19:00\nОсталось мест: 10.	fallback	2026-09-02 12:00:27.628628+00	2026-09-02 16:43:10.598319+00	144022504	p_event_cfef0016-e991-44ad-abd8-26d4ca12180f__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/c37f325c.png
27ecd426-f0a4-47b9-8fe7-bcaba2d024a1	event_soon:f30fbace-7d55-47a0-89fb-d9a2f2c67bf4	event_soon	f30fbace-7d55-47a0-89fb-d9a2f2c67bf4	🎬 SECRET COMEDY MOVIE NIGHT 🍿	⏰ Уже завтра — 🎬 SECRET COMEDY MOVIE NIGHT 🍿\n17:00 – 20:00\nОсталось мест: 20.	fallback	2026-09-04 10:15:28.119498+00	\N	\N	p_event_f30fbace-7d55-47a0-89fb-d9a2f2c67bf4__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/2d771a50.png
9b538042-7c47-4be5-9f1e-96ee6a1287ae	event:f30fbace-7d55-47a0-89fb-d9a2f2c67bf4	event	f30fbace-7d55-47a0-89fb-d9a2f2c67bf4	🎬 SECRET COMEDY MOVIE NIGHT 🍿	📅 Новое мероприятие — 🎬 SECRET COMEDY MOVIE NIGHT 🍿\n\nМеста можно занять заранее.	fallback	2026-09-04 10:15:34.783154+00	\N	\N	p_event_f30fbace-7d55-47a0-89fb-d9a2f2c67bf4__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/2d771a50.png
a18ce7a9-7ee1-4d66-8f73-1d79d01a8921	event:0ce84b37-3c7b-48b2-afd0-b1b1803acd82	event	0ce84b37-3c7b-48b2-afd0-b1b1803acd82	ENGLISH GROUP CLASS	📅 Новое мероприятие — ENGLISH GROUP CLASS\n\nМеста можно занять заранее.	fallback	2026-09-04 13:01:54.890757+00	\N	\N	p_event_0ce84b37-3c7b-48b2-afd0-b1b1803acd82__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/0674c40b.png
708bec85-33ce-492e-9abf-98ee54ff5862	event_soon:aca5a7e1-c840-4a6e-a472-6a8796a4012c	event_soon	aca5a7e1-c840-4a6e-a472-6a8796a4012c	WOODY WEEDPECKER × BAMBOO PARTY	⏰ Уже завтра — WOODY WEEDPECKER × BAMBOO PARTY\n15:50 – 23:50	fallback	2026-09-05 09:01:54.090684+00	\N	\N	p_event_aca5a7e1-c840-4a6e-a472-6a8796a4012c__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/1b620cba.png
bd04da08-4d32-4eb2-b47c-dac85a230115	event:cc4afa94-2e57-4384-8c02-a76d3e016875	event	cc4afa94-2e57-4384-8c02-a76d3e016875	🎮 MORTAL KOMBAT CHAMPIONSHIP + UFC CHALLENGE 🏆	📅 Новое мероприятие — 🎮 MORTAL KOMBAT CHAMPIONSHIP + UFC CHALLENGE 🏆\n\nМеста можно занять заранее.	fallback	2026-09-05 09:31:54.670461+00	2026-09-05 09:51:05.983574+00	311668439	p_event_cc4afa94-2e57-4384-8c02-a76d3e016875__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/093c130a.png
df24e8bd-8d77-4adc-864c-1d7de8971c3a	event_soon:0ce84b37-3c7b-48b2-afd0-b1b1803acd82	event_soon	0ce84b37-3c7b-48b2-afd0-b1b1803acd82	ENGLISH GROUP CLASS	⏰ Уже завтра — ENGLISH GROUP CLASS\n15:00 – 16:20\nОсталось мест: 20.	fallback	2026-09-07 08:01:53.282932+00	\N	\N	p_event_0ce84b37-3c7b-48b2-afd0-b1b1803acd82__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/0674c40b.png
1cb02be8-7f2c-45a4-a887-464f54ed1260	strain:66b8c446-b622-4965-8d4e-44a5fd14d8d5	strain	66b8c446-b622-4965-8d4e-44a5fd14d8d5	Dipz	🌿 Новинка в меню — Dipz\n\nУже доступен к заказу.	fallback	2026-09-07 15:01:53.957791+00	\N	\N	p_strain_66b8c446-b622-4965-8d4e-44a5fd14d8d5__promo_strain	https://bucket-production-0ae7.up.railway.app/media/uploads/23802338.png
5df701b4-b35e-4f13-98df-5ad5199df834	event:eb7ec009-40ce-4e08-bda0-a6aacdbc0f5c	event	eb7ec009-40ce-4e08-bda0-a6aacdbc0f5c	🏓🤖 PING PONG CHAMPIONSHIP — ЧЕЛОВЕК ПРОТИВ РОБОТА!	📅 Новое мероприятие — 🏓🤖 PING PONG CHAMPIONSHIP — ЧЕЛОВЕК ПРОТИВ РОБОТА!\n\nМеста можно занять заранее.	fallback	2026-09-07 17:46:54.386333+00	\N	\N	p_event_eb7ec009-40ce-4e08-bda0-a6aacdbc0f5c__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/33dacb98.png
0c4daf6d-8de0-466f-8bf5-53ee4abd6830	event_soon:cc4afa94-2e57-4384-8c02-a76d3e016875	event_soon	cc4afa94-2e57-4384-8c02-a76d3e016875	🎮 MORTAL KOMBAT CHAMPIONSHIP + UFC CHALLENGE 🏆	⏰ Уже завтра — 🎮 MORTAL KOMBAT CHAMPIONSHIP + UFC CHALLENGE 🏆\n20:00 – 23:20\nОсталось мест: 20.	fallback	2026-09-08 13:01:52.873361+00	\N	\N	p_event_cc4afa94-2e57-4384-8c02-a76d3e016875__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/093c130a.png
4b04fe25-d740-4ee8-9a4c-8e9068095607	event:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	event	8d5a08ed-2d32-4393-bfb4-fd4b615211e5	🎬🍿 MOVIE NIGHT В WOODY WEEDPECKER	📅 Новое мероприятие — 🎬🍿 MOVIE NIGHT В WOODY WEEDPECKER\n\nМеста можно занять заранее.	fallback	2026-09-09 11:46:54.259025+00	\N	\N	p_event_8d5a08ed-2d32-4393-bfb4-fd4b615211e5__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/7a833718.png
b58af10a-30e6-4fae-bb37-93935df1e007	event:491423b4-0791-4041-858e-3fb9c9327493	event	491423b4-0791-4041-858e-3fb9c9327493	🍊🌿 CANNABIS SOMMELIER NIGHT — 5 STRAINS • 5 STORIES	📅 Новое мероприятие — 🍊🌿 CANNABIS SOMMELIER NIGHT — 5 STRAINS • 5 STORIES\n\nМеста можно занять заранее.	fallback	2026-09-09 12:01:54.083377+00	\N	\N	p_event_491423b4-0791-4041-858e-3fb9c9327493__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/93d59e80.png
9b21320c-3a31-4689-817b-8db0495eec3a	event_soon:8d5a08ed-2d32-4393-bfb4-fd4b615211e5	event_soon	8d5a08ed-2d32-4393-bfb4-fd4b615211e5	🎬🍿 MOVIE NIGHT В WOODY WEEDPECKER	⏰ Уже завтра — 🎬🍿 MOVIE NIGHT В WOODY WEEDPECKER\n20:00\nОсталось мест: 20.	fallback	2026-09-09 13:01:53.182662+00	2026-09-09 19:31:39.28884+00	671473327	p_event_8d5a08ed-2d32-4393-bfb4-fd4b615211e5__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/7a833718.png
d4fbce86-ef4e-429f-bd03-1e5dea8c0e6f	strain:e7f9b237-3caa-4d59-8029-7f9f5cf013d4	strain	e7f9b237-3caa-4d59-8029-7f9f5cf013d4	LSD-25	🌿 Новинка в меню — LSD-25\n\nУже доступен к заказу.	fallback	2026-09-10 10:16:54.430339+00	\N	\N	p_strain_e7f9b237-3caa-4d59-8029-7f9f5cf013d4__promo_strain	https://bucket-production-0ae7.up.railway.app/media/uploads/ac8094f9.png
799cd75e-f5a2-45b4-b703-dc6d7dd4acec	strain:87d63a43-a131-49b0-aca0-3e1351c6d3f7	strain	87d63a43-a131-49b0-aca0-3e1351c6d3f7	ORANGE BUD	🌿 Новинка в меню — ORANGE BUD\n\nУже доступен к заказу.	fallback	2026-09-10 10:17:01.767185+00	\N	\N	p_strain_87d63a43-a131-49b0-aca0-3e1351c6d3f7__promo_strain	https://bucket-production-0ae7.up.railway.app/media/uploads/c06feefc.png
832ae1a3-8e85-4c66-a8d7-0229e3d90c10	event_soon:c581d17e-0295-4090-a734-c480650b5646	event_soon	c581d17e-0295-4090-a734-c480650b5646	🎮🥊 UFC + TEKKEN CHAMPIONSHIP NIGHT	⏰ Уже завтра — 🎮🥊 UFC + TEKKEN CHAMPIONSHIP NIGHT\n20:00\nОсталось мест: 20.	fallback	2026-09-16 11:36:36.142904+00	\N	\N	p_event_c581d17e-0295-4090-a734-c480650b5646__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/9a7b0f24.png
5ff6cc53-f797-4f64-bbab-43c7e2ad3518	event_soon:491423b4-0791-4041-858e-3fb9c9327493	event_soon	491423b4-0791-4041-858e-3fb9c9327493	🍊🌿 CANNABIS SOMMELIER NIGHT — 5 STRAINS • 5 STORIES	⏰ Уже завтра — 🍊🌿 CANNABIS SOMMELIER NIGHT — 5 STRAINS • 5 STORIES\n20:00\nОсталось мест: 20.	fallback	2026-09-10 13:01:52.988707+00	2026-09-11 08:39:56.66857+00	144022504	p_event_491423b4-0791-4041-858e-3fb9c9327493__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/93d59e80.png
170474b6-2cab-4178-9a95-c9dd96c3a0a8	event:bb71e336-25ce-4c67-890e-81255213d2c6	event	bb71e336-25ce-4c67-890e-81255213d2c6	MOVIE NIGHT — THE BIG LEBOWSKI	📅 Новое мероприятие — MOVIE NIGHT — THE BIG LEBOWSKI\n\nМеста можно занять заранее.	fallback	2026-09-16 11:36:42.835994+00	\N	\N	p_event_bb71e336-25ce-4c67-890e-81255213d2c6__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/1fafc1b7.png
e4a90348-93ae-436e-b8d8-b91e649aebe7	event:c581d17e-0295-4090-a734-c480650b5646	event	c581d17e-0295-4090-a734-c480650b5646	🎮🥊 UFC + TEKKEN CHAMPIONSHIP NIGHT	📅 Новое мероприятие — 🎮🥊 UFC + TEKKEN CHAMPIONSHIP NIGHT\n\nМеста можно занять заранее.	fallback	2026-09-16 11:36:48.239833+00	\N	\N	p_event_c581d17e-0295-4090-a734-c480650b5646__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/9a7b0f24.png
8e0f2a23-07ae-4e7b-9b1b-a835ce1e705f	event:d31cd83a-8f7b-49ac-b93d-bb89de04ad68	event	d31cd83a-8f7b-49ac-b93d-bb89de04ad68	🌿 CANNABIS SOMMELIER NIGHT	📅 Новое мероприятие — 🌿 CANNABIS SOMMELIER NIGHT\n\nМеста можно занять заранее.	fallback	2026-09-16 11:36:53.425702+00	\N	\N	p_event_d31cd83a-8f7b-49ac-b93d-bb89de04ad68__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/6a81aaf0.png
ce27b6b5-9645-4fa4-af59-ab18912c7483	event_soon:bb71e336-25ce-4c67-890e-81255213d2c6	event_soon	bb71e336-25ce-4c67-890e-81255213d2c6	MOVIE NIGHT — THE BIG LEBOWSKI	⏰ Уже завтра — MOVIE NIGHT — THE BIG LEBOWSKI\n20:00\nОсталось мест: 20.	fallback	2026-09-16 13:06:34.179604+00	\N	\N	p_event_bb71e336-25ce-4c67-890e-81255213d2c6__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/1fafc1b7.png
a76b0b5f-18cf-4f87-b5b6-0dc2f31df781	event:4d89cf80-454d-4f6c-a3d5-9ed8e7efb8ea	event	4d89cf80-454d-4f6c-a3d5-9ed8e7efb8ea	🔥 FRIDAY PRE-PARTY AT WOODY WEEDPECKER!	📅 Новое мероприятие — 🔥 FRIDAY PRE-PARTY AT WOODY WEEDPECKER!\n\nМеста можно занять заранее.	fallback	2026-09-16 14:06:35.452429+00	\N	\N	p_event_4d89cf80-454d-4f6c-a3d5-9ed8e7efb8ea__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/87d8ae9b.png
1b610cc5-41e9-4c10-8f71-1f7888259047	event_soon:d31cd83a-8f7b-49ac-b93d-bb89de04ad68	event_soon	d31cd83a-8f7b-49ac-b93d-bb89de04ad68	🌿 CANNABIS SOMMELIER NIGHT	⏰ Уже завтра — 🌿 CANNABIS SOMMELIER NIGHT\n20:00\nОсталось мест: 19.	fallback	2026-09-17 13:06:34.912067+00	\N	\N	p_event_d31cd83a-8f7b-49ac-b93d-bb89de04ad68__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/6a81aaf0.png
52fc4368-0509-4558-bd44-08b3f1252dd7	event_soon:4d89cf80-454d-4f6c-a3d5-9ed8e7efb8ea	event_soon	4d89cf80-454d-4f6c-a3d5-9ed8e7efb8ea	🔥 FRIDAY PRE-PARTY AT WOODY WEEDPECKER!	⏰ Уже завтра — 🔥 FRIDAY PRE-PARTY AT WOODY WEEDPECKER!\n20:00 – 23:00\nОсталось мест: 99.	fallback	2026-09-17 13:06:41.745248+00	\N	\N	p_event_4d89cf80-454d-4f6c-a3d5-9ed8e7efb8ea__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/87d8ae9b.png
198d3804-d58f-4557-9ba0-84ad4d23d1ff	event_soon:eb7ec009-40ce-4e08-bda0-a6aacdbc0f5c	event_soon	eb7ec009-40ce-4e08-bda0-a6aacdbc0f5c	🏓🤖 PING PONG CHAMPIONSHIP — ЧЕЛОВЕК ПРОТИВ РОБОТА!	⏰ Уже завтра — 🏓🤖 PING PONG CHAMPIONSHIP — ЧЕЛОВЕК ПРОТИВ РОБОТА!\n18:00\nОсталось мест: 12.	fallback	2026-09-19 11:06:34.442323+00	\N	\N	p_event_eb7ec009-40ce-4e08-bda0-a6aacdbc0f5c__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/33dacb98.png
7c5613b2-629b-4cca-8348-7323930a5118	event_soon:ff1d3c6f-8138-4d61-b12e-77a5ba32d924	event_soon	ff1d3c6f-8138-4d61-b12e-77a5ba32d924	🌴 WOODY WEEDPECKER AT BAMBOO MARKET!	⏰ Уже завтра — 🌴 WOODY WEEDPECKER AT BAMBOO MARKET!\n16:20\nОсталось мест: 100.	fallback	2026-09-20 05:36:25.826791+00	\N	\N	p_event_ff1d3c6f-8138-4d61-b12e-77a5ba32d924__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/fd2e6aa0.png
946eb106-5239-43d2-b7aa-29e2ac487d3f	event:ff1d3c6f-8138-4d61-b12e-77a5ba32d924	event	ff1d3c6f-8138-4d61-b12e-77a5ba32d924	🌴 WOODY WEEDPECKER AT BAMBOO MARKET!	📅 Новое мероприятие — 🌴 WOODY WEEDPECKER AT BAMBOO MARKET!\n\nМеста можно занять заранее.	fallback	2026-09-20 05:36:31.906818+00	\N	\N	p_event_ff1d3c6f-8138-4d61-b12e-77a5ba32d924__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/fd2e6aa0.png
7abcdfe0-886c-4c7e-a6bd-91d3daa0e31a	event_soon:dc141ae6-94d0-4989-96d4-715c1ac249a7	event_soon	dc141ae6-94d0-4989-96d4-715c1ac249a7	🇬🇧📚 ENGLISH GROUP CLASS	⏰ Уже завтра — 🇬🇧📚 ENGLISH GROUP CLASS\n15:00 – 16:00\nОсталось мест: 20.	fallback	2026-09-21 08:22:49.428436+00	\N	\N	p_event_dc141ae6-94d0-4989-96d4-715c1ac249a7__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/7bf72b81.png
ae56cda5-8792-471d-a2a2-a30031ab1644	event:dc141ae6-94d0-4989-96d4-715c1ac249a7	event	dc141ae6-94d0-4989-96d4-715c1ac249a7	🇬🇧📚 ENGLISH GROUP CLASS	📅 Новое мероприятие — 🇬🇧📚 ENGLISH GROUP CLASS\n\nМеста можно занять заранее.	fallback	2026-09-21 08:22:57.014889+00	\N	\N	p_event_dc141ae6-94d0-4989-96d4-715c1ac249a7__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/7bf72b81.png
70312bbe-df09-4ae7-bad3-721d80aba8f8	strain:7c75806d-3743-4e17-a288-df7e4a3a8e89	strain	7c75806d-3743-4e17-a288-df7e4a3a8e89	SUBZERO CHERRY	🌿 Новинка в меню — SUBZERO CHERRY\n\nУже доступен к заказу.	fallback	2026-09-21 10:27:09.976876+00	\N	\N	p_strain_7c75806d-3743-4e17-a288-df7e4a3a8e89__promo_strain	https://bucket-production-0ae7.up.railway.app/media/uploads/31ed4ff4.jpg
377f54f3-8113-43b7-8d6f-9b27c4850fbe	event_soon:08756b78-6f7e-48ca-bd68-4eb7ee001f06	event_soon	08756b78-6f7e-48ca-bd68-4eb7ee001f06	🥊 UFC CHAMPIONSHIP NIGHT 🥊	⏰ Уже завтра — 🥊 UFC CHAMPIONSHIP NIGHT 🥊\n20:00\nОсталось мест: 10.	fallback	2026-09-23 05:22:16.419007+00	\N	\N	p_event_08756b78-6f7e-48ca-bd68-4eb7ee001f06__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/a75cc4e0.jpg
6fc462b7-e6c9-4c99-8c1c-5400bc14a410	event:08756b78-6f7e-48ca-bd68-4eb7ee001f06	event	08756b78-6f7e-48ca-bd68-4eb7ee001f06	🥊 UFC CHAMPIONSHIP NIGHT 🥊	📅 Новое мероприятие — 🥊 UFC CHAMPIONSHIP NIGHT 🥊\n\nМеста можно занять заранее.	fallback	2026-09-23 05:22:24.063773+00	\N	\N	p_event_08756b78-6f7e-48ca-bd68-4eb7ee001f06__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/a75cc4e0.jpg
12db1015-2264-4c8b-ad59-c2fd9f84777c	event:5e00e4b7-b5b8-4780-aaf4-b9c91cc42edc	event	5e00e4b7-b5b8-4780-aaf4-b9c91cc42edc	🎧🌿 DJ PRE-PARTY + CANNABIS SOMMELIER NIGHT	📅 Новое мероприятие — 🎧🌿 DJ PRE-PARTY + CANNABIS SOMMELIER NIGHT\n\nМеста можно занять заранее.	fallback	2026-09-23 05:37:20.666578+00	\N	\N	p_event_5e00e4b7-b5b8-4780-aaf4-b9c91cc42edc__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/2d81e068.jpg
16e66504-d06d-4402-8443-4159791261db	event:5db6540b-61c7-4d5c-8aa5-5dff198fe77a	event	5db6540b-61c7-4d5c-8aa5-5dff198fe77a	🎬🍿 MOVIE NIGHT — THE BIG LEBOWSKI	📅 Новое мероприятие — 🎬🍿 MOVIE NIGHT — THE BIG LEBOWSKI\n\nМеста можно занять заранее.	fallback	2026-09-23 05:37:29.906144+00	\N	\N	p_event_5db6540b-61c7-4d5c-8aa5-5dff198fe77a__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/f9fad37a.jpg
dbef4742-ec33-49de-865a-61ef0ce5bd42	event_soon:5db6540b-61c7-4d5c-8aa5-5dff198fe77a	event_soon	5db6540b-61c7-4d5c-8aa5-5dff198fe77a	🎬🍿 MOVIE NIGHT — THE BIG LEBOWSKI	⏰ Уже завтра — 🎬🍿 MOVIE NIGHT — THE BIG LEBOWSKI\n20:00\nОсталось мест: 20.	fallback	2026-09-23 13:07:25.799905+00	\N	\N	p_event_5db6540b-61c7-4d5c-8aa5-5dff198fe77a__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/f9fad37a.jpg
147901b8-f2b8-4b7a-9be7-609f82e40cd1	strain:b2c9daf6-c53a-406f-9f11-c340bee8253f	strain	b2c9daf6-c53a-406f-9f11-c340bee8253f	CAJUN MINTZ	🌿 Новинка в меню — CAJUN MINTZ\n\nУже доступен к заказу.	fallback	2026-09-24 07:55:05.14316+00	\N	\N	p_strain_b2c9daf6-c53a-406f-9f11-c340bee8253f__promo_strain	https://bucket-production-0ae7.up.railway.app/media/uploads/05879d22.jpg
1b4e047f-2b08-4323-a97c-50938c636695	event_soon:5e00e4b7-b5b8-4780-aaf4-b9c91cc42edc	event_soon	5e00e4b7-b5b8-4780-aaf4-b9c91cc42edc	🎧🌿 DJ PRE-PARTY + CANNABIS SOMMELIER NIGHT	⏰ Уже завтра — 🎧🌿 DJ PRE-PARTY + CANNABIS SOMMELIER NIGHT\n20:00\nОсталось мест: 9.	fallback	2026-09-24 13:10:21.528727+00	\N	\N	p_event_5e00e4b7-b5b8-4780-aaf4-b9c91cc42edc__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/2d81e068.jpg
e7c94b34-26f5-4c59-a688-ad6ce14039b3	strain:c25e43c7-2451-45a5-a0ef-875bbf94a92b	strain	c25e43c7-2451-45a5-a0ef-875bbf94a92b	RUNTZ BUTTONZ	🌿 Новинка в меню — RUNTZ BUTTONZ\n\nУже доступен к заказу.	fallback	2026-09-24 14:55:14.137053+00	\N	\N	p_strain_c25e43c7-2451-45a5-a0ef-875bbf94a92b__promo_strain	https://bucket-production-0ae7.up.railway.app/media/uploads/aba6d655.jpg
00779575-1f96-42ab-8253-7eb5994cbdd2	strain:620b86b8-f082-46e7-9c0a-6a8f52cc368f	strain	620b86b8-f082-46e7-9c0a-6a8f52cc368f	GRAND MASTER SEXY	🌿 Новинка в меню — GRAND MASTER SEXY\n\nУже доступен к заказу.	fallback	2026-09-24 14:55:28.451394+00	\N	\N	p_strain_620b86b8-f082-46e7-9c0a-6a8f52cc368f__promo_strain	https://bucket-production-0ae7.up.railway.app/media/uploads/0eb247e5.jpg
d85d5d14-0402-4f9e-abd2-e62917eea809	strain:e3077e2b-b83f-4f58-aef9-a940828e8416	strain	e3077e2b-b83f-4f58-aef9-a940828e8416	🔫 COLT 45	🌿 Новинка в меню — 🔫 COLT 45\n\nУже доступен к заказу.	fallback	2026-09-27 07:52:40.115269+00	\N	\N	p_strain_e3077e2b-b83f-4f58-aef9-a940828e8416__promo_strain	https://bucket-production-0ae7.up.railway.app/media/uploads/fda6d78c.jpg
8a53610d-958a-48b3-a1de-6a8d5f227fc5	strain:576bf586-eb34-4e6b-8d81-edf1f85b3562	strain	576bf586-eb34-4e6b-8d81-edf1f85b3562	🍏 GREEN APPLE KUSH	🌿 Новинка в меню — 🍏 GREEN APPLE KUSH\n\nУже доступен к заказу.	fallback	2026-09-27 07:52:47.960507+00	\N	\N	p_strain_576bf586-eb34-4e6b-8d81-edf1f85b3562__promo_strain	https://bucket-production-0ae7.up.railway.app/media/uploads/79ad4efa.jpg
9b5fbdeb-11d4-4694-b322-3286d283ecff	event_soon:eddf7f69-b14f-4604-b6cf-9277f0e8c5e0	event_soon	eddf7f69-b14f-4604-b6cf-9277f0e8c5e0	🇬🇧📚 ENGLISH CONVERSATION CLUB	⏰ Уже завтра — 🇬🇧📚 ENGLISH CONVERSATION CLUB\n17:51\nОсталось мест: 20.	fallback	2026-09-28 10:52:39.836898+00	\N	\N	p_event_eddf7f69-b14f-4604-b6cf-9277f0e8c5e0__promo_event_soon	\N
8e083a0e-5653-4dc3-af1c-a90e12ecf7db	event:eddf7f69-b14f-4604-b6cf-9277f0e8c5e0	event	eddf7f69-b14f-4604-b6cf-9277f0e8c5e0	🇬🇧📚 ENGLISH CONVERSATION CLUB	📅 Новое мероприятие — 🇬🇧📚 ENGLISH CONVERSATION CLUB\n\nМеста можно занять заранее.	fallback	2026-09-28 10:52:46.096042+00	\N	\N	p_event_eddf7f69-b14f-4604-b6cf-9277f0e8c5e0__promo_event	\N
0b1a46d4-24f1-45bd-9412-28fef94b4fb3	event:7f697188-8770-446a-95d9-653dca6e6f97	event	7f697188-8770-446a-95d9-653dca6e6f97	🎶🌿 GROOVY TUNES PRE-PARTY + CANNABIS SOMMELIER NIGHT	📅 Новое мероприятие — 🎶🌿 GROOVY TUNES PRE-PARTY + CANNABIS SOMMELIER NIGHT\n\nМеста можно занять заранее.	fallback	2026-09-29 14:26:52.213123+00	\N	\N	p_event_7f697188-8770-446a-95d9-653dca6e6f97__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/f1ec435e.jpg
6012db96-ce5e-4bb5-833b-6710db34321a	event_soon:7f697188-8770-446a-95d9-653dca6e6f97	event_soon	7f697188-8770-446a-95d9-653dca6e6f97	🎶🌿 GROOVY TUNES PRE-PARTY + CANNABIS SOMMELIER NIGHT	⏰ Уже завтра — 🎶🌿 GROOVY TUNES PRE-PARTY + CANNABIS SOMMELIER NIGHT\n18:00\nОсталось мест: 49.	fallback	2026-10-01 11:11:52.194719+00	\N	\N	p_event_7f697188-8770-446a-95d9-653dca6e6f97__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/f1ec435e.jpg
bfb91b47-2d65-4a65-924a-b356f3538f12	event_soon:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	event_soon	58fd02cc-7fe3-44c4-bc29-9998b0519e4a	🇬🇧📚 ENGLISH GROUP CLASSES	⏰ Уже завтра — 🇬🇧📚 ENGLISH GROUP CLASSES\n15:00\nОсталось мест: 30.	fallback	2026-10-04 08:11:51.82226+00	\N	\N	p_event_58fd02cc-7fe3-44c4-bc29-9998b0519e4a__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/deb612c2.jpg
34338807-cda4-4f06-8b9a-b65303a5a0f6	strain:3d6c2e02-26d3-4d69-9897-85b458e39326	strain	3d6c2e02-26d3-4d69-9897-85b458e39326	Dipz	🌿 Новинка в меню — Dipz\n\nУже доступен к заказу.	fallback	2026-10-08 09:26:59.214176+00	\N	\N	p_strain_3d6c2e02-26d3-4d69-9897-85b458e39326__promo_strain	https://bucket-production-0ae7.up.railway.app/media/uploads/56ec9854.jpg
42fd61cb-73c4-41c4-a073-5de4e23eda5d	event:58fd02cc-7fe3-44c4-bc29-9998b0519e4a	event	58fd02cc-7fe3-44c4-bc29-9998b0519e4a	🇬🇧📚 ENGLISH GROUP CLASSES	📅 Новое мероприятие — 🇬🇧📚 ENGLISH GROUP CLASSES\n\nМеста можно занять заранее.	fallback	2026-10-04 08:11:58.066408+00	2026-10-04 12:43:27.845919+00	144022504	p_event_58fd02cc-7fe3-44c4-bc29-9998b0519e4a__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/deb612c2.jpg
6e8e50c1-18c0-4da2-b323-4382cb6088bc	event:53150a2d-d766-4bd5-b5b4-e2560d898e18	event	53150a2d-d766-4bd5-b5b4-e2560d898e18	🎶 PRIVATE DJ SET & CHILL PRE-PARTY 🎶	📅 Новое мероприятие — 🎶 PRIVATE DJ SET & CHILL PRE-PARTY 🎶\n\nМеста можно занять заранее.	fallback	2026-10-06 06:11:50.78618+00	\N	\N	p_event_53150a2d-d766-4bd5-b5b4-e2560d898e18__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/dc5cfec1.jpg
11d9e568-0ad8-4428-8c87-408eeba9c115	strain:21425064-8687-42a5-a7bc-83875c7091fe	strain	21425064-8687-42a5-a7bc-83875c7091fe	Lsd25	🌿 Новинка в меню — Lsd25\n\nУже доступен к заказу.	fallback	2026-10-08 09:26:51.316285+00	\N	\N	p_strain_21425064-8687-42a5-a7bc-83875c7091fe__promo_strain	https://bucket-production-0ae7.up.railway.app/media/uploads/785c5c93.jpg
9604cca5-ecfb-467a-a270-79a64c4ef394	strain:b588dfba-bc48-41e2-8b82-b7dbb0f73fdb	strain	b588dfba-bc48-41e2-8b82-b7dbb0f73fdb	KHALIFA KUSH	🌿 Новинка в меню — KHALIFA KUSH\n\nУже доступен к заказу.	fallback	2026-10-08 09:41:52.085892+00	\N	\N	p_strain_b588dfba-bc48-41e2-8b82-b7dbb0f73fdb__promo_strain	https://bucket-production-0ae7.up.railway.app/media/uploads/b038f607.jpg
bc0bbf8c-0736-4cc8-a86b-ed2aa07a99a4	strain:52b8e389-0f7b-45ab-aa7c-96acab315b13	strain	52b8e389-0f7b-45ab-aa7c-96acab315b13	ORANGE BUD	🌿 Новинка в меню — ORANGE BUD\n\nУже доступен к заказу.	fallback	2026-10-08 09:41:59.625585+00	\N	\N	p_strain_52b8e389-0f7b-45ab-aa7c-96acab315b13__promo_strain	https://bucket-production-0ae7.up.railway.app/media/uploads/5c727109.jpg
93fd7c72-04df-45d7-87e2-e45fdea8efad	strain:bbb41d1f-8763-4bb7-8540-f0a80527bb7a	strain	bbb41d1f-8763-4bb7-8540-f0a80527bb7a	🥛 MILK MONKEY	🌿 Новинка в меню — 🥛 MILK MONKEY\n\nУже доступен к заказу.	fallback	2026-10-08 09:56:50.570788+00	\N	\N	p_strain_bbb41d1f-8763-4bb7-8540-f0a80527bb7a__promo_strain	https://bucket-production-0ae7.up.railway.app/media/uploads/c2610d07.jpg
bfb6536f-c12a-4222-a670-5b95f31d8bbd	event_soon:53150a2d-d766-4bd5-b5b4-e2560d898e18	event_soon	53150a2d-d766-4bd5-b5b4-e2560d898e18	🎶 PRIVATE DJ SET & CHILL PRE-PARTY 🎶	⏰ Уже завтра — 🎶 PRIVATE DJ SET & CHILL PRE-PARTY 🎶\n18:00\nОсталось мест: 50.	fallback	2026-10-08 11:11:51.233771+00	\N	\N	p_event_53150a2d-d766-4bd5-b5b4-e2560d898e18__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/dc5cfec1.jpg
5c916a04-f38b-43f8-8e2e-01e3a58cc3a5	set:65dd71bd-b223-48ef-8846-3847e6988d10	set	65dd71bd-b223-48ef-8846-3847e6988d10	WOODY FLAVOR COLLECTION 🍒🍋	🎁 Новый набор — WOODY FLAVOR COLLECTION 🍒🍋\n\nСобран со скидкой к обычной цене.	fallback	2026-10-09 06:56:51.47649+00	\N	\N	p_set_65dd71bd-b223-48ef-8846-3847e6988d10__promo_set	https://bucket-production-0ae7.up.railway.app/media/uploads/91a58419.jpg
3b7f24b5-0455-4653-b232-c6fb88210baf	set:e587efdd-7f25-4c04-942d-dde6095b7d6b	set	e587efdd-7f25-4c04-942d-dde6095b7d6b	WOODY PREMIUM SELECTION 👑	🎁 Новый набор — WOODY PREMIUM SELECTION 👑\n\nСобран со скидкой к обычной цене.	fallback	2026-10-09 07:11:50.941016+00	\N	\N	p_set_e587efdd-7f25-4c04-942d-dde6095b7d6b__promo_set	https://bucket-production-0ae7.up.railway.app/media/uploads/6e1835a3.jpg
d90a9497-eba1-4f47-8130-2cef480424d5	set:0eb37bbb-3d7d-4c95-bfbf-e572f119fedb	set	0eb37bbb-3d7d-4c95-bfbf-e572f119fedb	WOODY EXOTIC SELECTION 🌴	🎁 Новый набор — WOODY EXOTIC SELECTION 🌴\n\nСобран со скидкой к обычной цене.	fallback	2026-10-09 07:26:51.711999+00	\N	\N	p_set_0eb37bbb-3d7d-4c95-bfbf-e572f119fedb__promo_set	https://bucket-production-0ae7.up.railway.app/media/uploads/b6401703.jpg
e18a5293-ad10-47df-9d6f-133c428c40d5	event:41d65c94-3023-4b32-9f3c-fc220ad16090	event	41d65c94-3023-4b32-9f3c-fc220ad16090	🧠 NEURO BREAKFAST · Нейро Бизнес-завтрак	📅 Новое мероприятие — 🧠 NEURO BREAKFAST · Нейро Бизнес-завтрак\n\nМеста можно занять заранее.	fallback	2026-10-10 09:41:50.672832+00	\N	\N	p_event_41d65c94-3023-4b32-9f3c-fc220ad16090__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/34cda38d.jpeg
ca6e061d-8194-42a5-98b0-d41cafaf9c4c	event_soon:77252028-a633-4fac-959b-4577063c6dfe	event_soon	77252028-a633-4fac-959b-4577063c6dfe	Gta6	⏰ Уже завтра — Gta6\n00:00	fallback	2026-11-18 06:21:30.842701+00	\N	\N	p_event_77252028-a633-4fac-959b-4577063c6dfe__promo_event_soon	\N
a844f25f-f2e5-4d67-b056-b13cd8ce7c7b	accessory:1924177a-09e1-45ef-8eaf-e9e36dd5702c	accessory	1924177a-09e1-45ef-8eaf-e9e36dd5702c	MNML So Big Bong	📦 Новый аксессуар — MNML So Big Bong\n\nЗабрать можно вместе с заказом.	fallback	2026-10-10 10:41:55.66502+00	\N	\N	p_acc_1924177a-09e1-45ef-8eaf-e9e36dd5702c__promo_accessory	https://bucket-production-0ae7.up.railway.app/media/uploads/7cfcb770.jpg
6c11cdf5-2eb9-4f1d-a252-ee01c96a56ca	accessory:91824631-003e-4a60-ae60-c5b421ddb67a	accessory	91824631-003e-4a60-ae60-c5b421ddb67a	MNML Bong 	📦 Новый аксессуар — MNML Bong \n\nЗабрать можно вместе с заказом.	fallback	2026-10-10 10:42:02.92674+00	\N	\N	p_acc_91824631-003e-4a60-ae60-c5b421ddb67a__promo_accessory	https://bucket-production-0ae7.up.railway.app/media/uploads/20847a7a.jpg
e2355869-4828-413a-8404-72209c0a16b1	accessory:d7e4f5f8-3a57-49dc-aca1-6142bc7e91ba	accessory	d7e4f5f8-3a57-49dc-aca1-6142bc7e91ba	Big Bong from Woody	📦 Новый аксессуар — Big Bong from Woody\n\nЗабрать можно вместе с заказом.	fallback	2026-10-10 10:42:09.204378+00	\N	\N	p_acc_d7e4f5f8-3a57-49dc-aca1-6142bc7e91ba__promo_accessory	https://bucket-production-0ae7.up.railway.app/media/uploads/90b66612.jpg
3fdd1d77-deec-4f7a-a7e2-54978af29b1b	accessory:592728cf-9344-4354-a1b3-e204300f7d92	accessory	592728cf-9344-4354-a1b3-e204300f7d92	Bong medium Size	📦 Новый аксессуар — Bong medium Size\n\nЗабрать можно вместе с заказом.	fallback	2026-10-10 10:42:15.581424+00	\N	\N	p_acc_592728cf-9344-4354-a1b3-e204300f7d92__promo_accessory	https://bucket-production-0ae7.up.railway.app/media/uploads/96651eb2.jpg
1a35f334-e27c-4ec5-8293-cb2c30626286	accessory:aa2053f4-f762-4f86-91d8-0501497a2986	accessory	aa2053f4-f762-4f86-91d8-0501497a2986	Papers with map Koh Phangan	📦 Новый аксессуар — Papers with map Koh Phangan\n\nЗабрать можно вместе с заказом.	fallback	2026-10-10 10:42:21.149071+00	\N	\N	p_acc_aa2053f4-f762-4f86-91d8-0501497a2986__promo_accessory	https://bucket-production-0ae7.up.railway.app/media/uploads/bc351956.jpg
3f9c6c78-a994-4a16-80bd-fe9f7b4df85a	event:af0d43ad-9f74-4592-a775-18f6b85c6998	event	af0d43ad-9f74-4592-a775-18f6b85c6998	🇬🇧📚 ENGLISH GROUP CLASS	📅 Новое мероприятие — 🇬🇧📚 ENGLISH GROUP CLASS\n\nМеста можно занять заранее.	fallback	2026-10-10 11:56:51.347877+00	\N	\N	p_event_af0d43ad-9f74-4592-a775-18f6b85c6998__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/2a699589.jpg
6f8e4764-5a8c-462a-b595-f0cff38ae21d	event:8c558f80-8b4e-4f48-a58a-bb40b4ad1c1d	event	8c558f80-8b4e-4f48-a58a-bb40b4ad1c1d	Hip-Hop Day 🌟	📅 Новое мероприятие — Hip-Hop Day 🌟\n\nМеста можно занять заранее.	fallback	2026-10-10 12:56:50.877636+00	\N	\N	p_event_8c558f80-8b4e-4f48-a58a-bb40b4ad1c1d__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/a0673014.jpg
13c0a276-09ef-4e63-8b83-7648e17189bf	event:84b943b4-d8bb-4afb-b7b7-3a8c93280eb9	event	84b943b4-d8bb-4afb-b7b7-3a8c93280eb9	🥔🔥 DRANIKI DAY — ВКУС БЕЛАРУСИ В WOODY WEEDPECKER	📅 Новое мероприятие — 🥔🔥 DRANIKI DAY — ВКУС БЕЛАРУСИ В WOODY WEEDPECKER\n\nМеста можно занять заранее.	fallback	2026-10-12 07:41:50.827212+00	\N	\N	p_event_84b943b4-d8bb-4afb-b7b7-3a8c93280eb9__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/3c2ad481.jpg
7bf3e30a-d1ab-484d-84bf-44836ac4f13a	event_soon:af0d43ad-9f74-4592-a775-18f6b85c6998	event_soon	af0d43ad-9f74-4592-a775-18f6b85c6998	🇬🇧📚 ENGLISH GROUP CLASS	⏰ Уже завтра — 🇬🇧📚 ENGLISH GROUP CLASS\n15:00\nОсталось мест: 19.	fallback	2026-10-12 08:11:51.10619+00	\N	\N	p_event_af0d43ad-9f74-4592-a775-18f6b85c6998__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/2a699589.jpg
7308c046-f2e3-49db-a3f6-ad2f24a44890	event:4a0c96ad-8c5d-4deb-93f4-70089fcab721	event	4a0c96ad-8c5d-4deb-93f4-70089fcab721	October 17 — Cannabis Sommelier & Community Day 🍃🍵	📅 Новое мероприятие — October 17 — Cannabis Sommelier & Community Day 🍃🍵\n\nМеста можно занять заранее.	fallback	2026-10-12 08:11:57.1219+00	\N	\N	p_event_4a0c96ad-8c5d-4deb-93f4-70089fcab721__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/20c0f770.jpg
7b087bef-5b6c-4a84-a018-cdd1dda7f533	event:e9195c62-aa69-4c26-9fc0-b98b5a84c24f	event	e9195c62-aa69-4c26-9fc0-b98b5a84c24f	🎧 PRIVATE DJ SET — SECRET GUEST	📅 Новое мероприятие — 🎧 PRIVATE DJ SET — SECRET GUEST\n\nМеста можно занять заранее.	fallback	2026-10-12 08:41:51.606768+00	\N	\N	p_event_e9195c62-aa69-4c26-9fc0-b98b5a84c24f__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/edfaaf02.jpg
cc4343e1-69da-4227-b516-843867a05f3a	event_soon:8c558f80-8b4e-4f48-a58a-bb40b4ad1c1d	event_soon	8c558f80-8b4e-4f48-a58a-bb40b4ad1c1d	Hip-Hop Day 🌟	⏰ Уже завтра — Hip-Hop Day 🌟\n17:00\nОсталось мест: 10.	fallback	2026-10-12 10:11:51.962206+00	\N	\N	p_event_8c558f80-8b4e-4f48-a58a-bb40b4ad1c1d__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/5bf40eef.jpg
0b22511e-7495-4363-a7a1-04b2f758e7aa	event:045cbf80-b391-4808-8fa5-b5db492ee9f4	event	045cbf80-b391-4808-8fa5-b5db492ee9f4	🎮🔥 FIFA & MORTAL KOMBAT CHAMPIONSHIP NIGHT	📅 Новое мероприятие — 🎮🔥 FIFA & MORTAL KOMBAT CHAMPIONSHIP NIGHT\n\nМеста можно занять заранее.	fallback	2026-10-13 08:26:52.417615+00	\N	\N	p_event_045cbf80-b391-4808-8fa5-b5db492ee9f4__promo_event	https://bucket-production-0ae7.up.railway.app/media/uploads/f627d791.jpg
be4d6e19-6753-4a2a-9b3e-5ac2cfd540f0	strain:b9e0158e-f6c8-4502-9146-2e182b8d7c68	strain	b9e0158e-f6c8-4502-9146-2e182b8d7c68	🍨 GELATO 41 — BACIO GELATO	🌿 Новинка в меню — 🍨 GELATO 41 — BACIO GELATO\n\nУже доступен к заказу.	fallback	2026-10-13 08:56:52.428099+00	\N	\N	p_strain_b9e0158e-f6c8-4502-9146-2e182b8d7c68__promo_strain	https://bucket-production-0ae7.up.railway.app/media/uploads/dbeedb16.jpg
3d3c29c1-1a71-4e5b-8805-064ab2c0a9a6	event_soon:045cbf80-b391-4808-8fa5-b5db492ee9f4	event_soon	045cbf80-b391-4808-8fa5-b5db492ee9f4	🎮🔥 FIFA & MORTAL KOMBAT CHAMPIONSHIP NIGHT	⏰ Уже завтра — 🎮🔥 FIFA & MORTAL KOMBAT CHAMPIONSHIP NIGHT\n20:00\nОсталось мест: 20.	fallback	2026-10-13 13:11:51.44661+00	\N	\N	p_event_045cbf80-b391-4808-8fa5-b5db492ee9f4__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/f627d791.jpg
b0889161-392f-4109-a3b2-e963e67d644c	event_soon:41d65c94-3023-4b32-9f3c-fc220ad16090	event_soon	41d65c94-3023-4b32-9f3c-fc220ad16090	🧠 NEURO BREAKFAST · Нейро Бизнес-завтрак	⏰ Уже завтра — 🧠 NEURO BREAKFAST · Нейро Бизнес-завтрак\n12:00 – 14:00\nОсталось мест: 19.	fallback	2026-10-14 05:11:51.310666+00	2026-10-14 05:15:39.560738+00	144022504	p_event_41d65c94-3023-4b32-9f3c-fc220ad16090__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/f49c35d9.jpeg
06e006a2-8097-4744-ac3a-ae66f6a2a11e	event_soon:e9195c62-aa69-4c26-9fc0-b98b5a84c24f	event_soon	e9195c62-aa69-4c26-9fc0-b98b5a84c24f	🎧 PRIVATE DJ SET — SECRET GUEST	⏰ Уже завтра — 🎧 PRIVATE DJ SET — SECRET GUEST\n18:30\nОсталось мест: 50.	fallback	2026-10-15 11:41:51.949074+00	\N	\N	p_event_e9195c62-aa69-4c26-9fc0-b98b5a84c24f__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/edfaaf02.jpg
f1918b69-19c2-4fd4-8cb0-ebe810fe06b2	event_soon:4a0c96ad-8c5d-4deb-93f4-70089fcab721	event_soon	4a0c96ad-8c5d-4deb-93f4-70089fcab721	October 17 — Cannabis Sommelier & Community Day 🍃🍵	⏰ Уже завтра — October 17 — Cannabis Sommelier & Community Day 🍃🍵\n16:20\nОсталось мест: 19.	fallback	2026-10-16 09:26:50.756608+00	\N	\N	p_event_4a0c96ad-8c5d-4deb-93f4-70089fcab721__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/20c0f770.jpg
782bc8b1-d7c6-470b-81e3-1c8a37899b9c	event_soon:84b943b4-d8bb-4afb-b7b7-3a8c93280eb9	event_soon	84b943b4-d8bb-4afb-b7b7-3a8c93280eb9	🥔🔥 DRANIKI DAY — ВКУС БЕЛАРУСИ В WOODY WEEDPECKER	⏰ Уже завтра — 🥔🔥 DRANIKI DAY — ВКУС БЕЛАРУСИ В WOODY WEEDPECKER\n12:00 – 00:00\nОсталось мест: 20.	fallback	2026-10-17 05:11:50.948747+00	\N	\N	p_event_84b943b4-d8bb-4afb-b7b7-3a8c93280eb9__promo_event_soon	https://bucket-production-0ae7.up.railway.app/media/uploads/3c2ad481.jpg
0ddd0eff-8bfa-48fb-b543-4f01ed96c663	event_soon:2de591e8-d23b-4130-962d-4471db811503	event_soon	2de591e8-d23b-4130-962d-4471db811503	🎨🌿 PUFF & PAINT — CREATIVE EVENING	⏰ Уже завтра — 🎨🌿 PUFF & PAINT — CREATIVE EVENING\n18:00\nОсталось мест: 20.	fallback	2026-11-03 11:00:53.579828+00	\N	\N	p_event_2de591e8-d23b-4130-962d-4471db811503__promo_event_soon	\N
0519ef4c-0597-481e-9300-587f19d2d524	event:2de591e8-d23b-4130-962d-4471db811503	event	2de591e8-d23b-4130-962d-4471db811503	🎨🌿 PUFF & PAINT — CREATIVE EVENING	📅 Новое мероприятие — 🎨🌿 PUFF & PAINT — CREATIVE EVENING\n\nМеста можно занять заранее.	fallback	2026-11-03 11:00:53.853199+00	\N	\N	p_event_2de591e8-d23b-4130-962d-4471db811503__promo_event	\N
69563499-667d-4427-a06b-35b7b31efc51	event:a56ede5e-286f-4bac-8123-1c24ba6ce545	event	a56ede5e-286f-4bac-8123-1c24ba6ce545	🌿✨ BLOSSOM FARM x CANNABIS SOMMELIER NIGHT	📅 Новое мероприятие — 🌿✨ BLOSSOM FARM x CANNABIS SOMMELIER NIGHT\n\nМеста можно занять заранее.	fallback	2026-11-03 11:41:38.030225+00	\N	\N	p_event_a56ede5e-286f-4bac-8123-1c24ba6ce545__promo_event	\N
3078b43f-b8cf-4f5f-9b40-f1877022af07	event:d30e8459-4721-4961-97d7-dc4872284027	event	d30e8459-4721-4961-97d7-dc4872284027	🎧 Sunset Session — DJ на террасе	📅 Новое мероприятие — 🎧 Sunset Session — DJ на террасе\n\nМеста можно занять заранее.	fallback	2026-11-15 17:47:11.405438+00	\N	\N	p_event_d30e8459-4721-4961-97d7-dc4872284027__promo_event	\N
1db5ce39-dfde-4cdc-8b28-d2774e9dad60	event:1c6b466e-1eb9-46d7-8d90-0a1262416afd	event	1c6b466e-1eb9-46d7-8d90-0a1262416afd	🎬 Кинопоказ под открытым небом	📅 Новое мероприятие — 🎬 Кинопоказ под открытым небом\n\nМеста можно занять заранее.	fallback	2026-11-15 17:47:12.019343+00	\N	\N	p_event_1c6b466e-1eb9-46d7-8d90-0a1262416afd__promo_event	\N
7d51b9d8-3c74-4e32-a987-c8afa109b7d5	event:c22922af-d567-48dd-bbe6-6cd7ffe9de6a	event	c22922af-d567-48dd-bbe6-6cd7ffe9de6a	🍜 Фуд-маркет комьюнити	📅 Новое мероприятие — 🍜 Фуд-маркет комьюнити\n\nМеста можно занять заранее.	fallback	2026-11-15 17:47:12.573209+00	\N	\N	p_event_c22922af-d567-48dd-bbe6-6cd7ffe9de6a__promo_event	\N
6285d3c1-ef5c-485e-9cd0-874625cc2bbf	event:9d66da8e-c691-478c-97fc-26e9a87cf3f5	event	9d66da8e-c691-478c-97fc-26e9a87cf3f5	🏖 Beach Cleanup + BBQ	📅 Новое мероприятие — 🏖 Beach Cleanup + BBQ\n\nМеста можно занять заранее.	fallback	2026-11-15 17:47:13.116248+00	\N	\N	p_event_9d66da8e-c691-478c-97fc-26e9a87cf3f5__promo_event	\N
490e7dde-30c1-4c2d-b4f0-880ba41e6fe9	event:7f0b4f77-de63-4ce5-b455-84dfbcb94c7c	event	7f0b4f77-de63-4ce5-b455-84dfbcb94c7c	🎨 Open Mic & Jam Night	📅 Новое мероприятие — 🎨 Open Mic & Jam Night\n\nМеста можно занять заранее.	fallback	2026-11-15 17:47:13.660574+00	\N	\N	p_event_7f0b4f77-de63-4ce5-b455-84dfbcb94c7c__promo_event	\N
43924ea9-f2bc-4ca1-8d41-4bdb2839de92	event:ddc3b239-11d0-4443-8545-3a266f197723	event	ddc3b239-11d0-4443-8545-3a266f197723	🎧 TEST DJ Night — тестовая афиша 1	📅 Новое мероприятие — 🎧 TEST DJ Night — тестовая афиша 1\n\nМеста можно занять заранее.	fallback	2026-11-17 16:58:42.841461+00	\N	\N	p_event_ddc3b239-11d0-4443-8545-3a266f197723__promo_event	\N
54519de1-3e1b-4c0a-8b5f-3723668796ac	event:4a0ed5c1-9459-49dc-96bb-c238ad161df6	event	4a0ed5c1-9459-49dc-96bb-c238ad161df6	🎬 TEST Movie Night — тестовая афиша 2	📅 Новое мероприятие — 🎬 TEST Movie Night — тестовая афиша 2\n\nМеста можно занять заранее.	fallback	2026-11-17 16:58:43.600364+00	\N	\N	p_event_4a0ed5c1-9459-49dc-96bb-c238ad161df6__promo_event	\N
9e081f85-7f67-4453-a6c6-4121b4ad3f0e	event:77252028-a633-4fac-959b-4577063c6dfe	event	77252028-a633-4fac-959b-4577063c6dfe	Gta6	📅 Новое мероприятие — Gta6\n\nМеста можно занять заранее.	fallback	2026-11-18 06:21:30.937302+00	\N	\N	p_event_77252028-a633-4fac-959b-4577063c6dfe__promo_event	\N
41c68a7b-cdee-4173-8e18-d9d634ec982d	event_soon:d30e8459-4721-4961-97d7-dc4872284027	event_soon	d30e8459-4721-4961-97d7-dc4872284027	🎧 Sunset Session — DJ на террасе	⏰ Уже завтра — 🎧 Sunset Session — DJ на террасе\n18:45 – 22:45\nОсталось мест: 40.	fallback	2026-11-18 11:51:30.834902+00	\N	\N	p_event_d30e8459-4721-4961-97d7-dc4872284027__promo_event_soon	\N
8d38717c-dd1c-444c-a6bc-aa35e2c0d77e	event_soon:4a0ed5c1-9459-49dc-96bb-c238ad161df6	event_soon	4a0ed5c1-9459-49dc-96bb-c238ad161df6	🎬 TEST Movie Night — тестовая афиша 2	⏰ Уже завтра — 🎬 TEST Movie Night — тестовая афиша 2\n02:00 – 05:00\nОсталось мест: 30.	fallback	2026-11-18 14:51:30.819943+00	\N	\N	p_event_4a0ed5c1-9459-49dc-96bb-c238ad161df6__promo_event_soon	\N
2ad7f494-f413-4f74-a6c0-89c735ac38d4	event:e315c9ee-4b72-4615-9569-cb45b9828cd4	event	e315c9ee-4b72-4615-9569-cb45b9828cd4	Gta6	📅 Новое мероприятие — Gta6\n\nМеста можно занять заранее.	fallback	2026-11-19 17:16:48.165706+00	\N	\N	p_event_e315c9ee-4b72-4615-9569-cb45b9828cd4__promo_event	\N
5ada2e00-4036-45ff-9590-3983767eb00b	event:f7943c85-1810-4389-9bb0-552d4b8840e5	event	f7943c85-1810-4389-9bb0-552d4b8840e5	Gta6	📅 Новое мероприятие — Gta6\n\nМеста можно занять заранее.	fallback	2026-11-19 17:16:48.454914+00	\N	\N	p_event_f7943c85-1810-4389-9bb0-552d4b8840e5__promo_event	\N
95fc5f1c-6d06-4e35-a0f5-a5dbcd3a253e	event:2266ebfa-aa51-4a1e-8ef3-96a92efc2dd0	event	2266ebfa-aa51-4a1e-8ef3-96a92efc2dd0	Gta6	📅 Новое мероприятие — Gta6\n\nМеста можно занять заранее.	fallback	2026-11-19 17:16:48.69694+00	\N	\N	p_event_2266ebfa-aa51-4a1e-8ef3-96a92efc2dd0__promo_event	\N
1ab420c4-80bb-4f94-9710-0d6761bc2250	event_soon:f7943c85-1810-4389-9bb0-552d4b8840e5	event_soon	f7943c85-1810-4389-9bb0-552d4b8840e5	Gta6	⏰ Уже завтра — Gta6\n11:11	fallback	2026-11-20 04:16:48.140457+00	\N	\N	p_event_f7943c85-1810-4389-9bb0-552d4b8840e5__promo_event_soon	\N
2df5cc88-914e-4c24-a273-4c61fefa2e1a	event_soon:e315c9ee-4b72-4615-9569-cb45b9828cd4	event_soon	e315c9ee-4b72-4615-9569-cb45b9828cd4	Gta6	⏰ Уже завтра — Gta6\n11:11	fallback	2026-11-20 04:16:48.183379+00	\N	\N	p_event_e315c9ee-4b72-4615-9569-cb45b9828cd4__promo_event_soon	\N
bae1525f-a684-4805-8ad8-1a8fbe5184de	event_soon:2266ebfa-aa51-4a1e-8ef3-96a92efc2dd0	event_soon	2266ebfa-aa51-4a1e-8ef3-96a92efc2dd0	Gta6	⏰ Уже завтра — Gta6\n00:13	fallback	2026-11-20 17:16:48.123275+00	\N	\N	p_event_2266ebfa-aa51-4a1e-8ef3-96a92efc2dd0__promo_event_soon	\N
8bd1d02f-cb2a-4359-8903-3ee6bd082a50	event:gta-seed-beach-002	event	gta-seed-beach-002	Три секретных пляжа	📅 Новое мероприятие — Три секретных пляжа\n\nМеста можно занять заранее.	fallback	2026-11-26 14:12:23.76485+00	\N	\N	p_event_gta-seed-beach-002__promo_event	\N
7ab2d04c-0747-4b4e-aafb-05a2e019132d	event:gta-seed-quad-001	event	gta-seed-quad-001	Квадро-квест «Огни заката»	📅 Новое мероприятие — Квадро-квест «Огни заката»\n\nМеста можно занять заранее.	fallback	2026-11-26 14:12:27.294114+00	\N	\N	p_event_gta-seed-quad-001__promo_event	\N
4b766396-5add-4e9e-9c78-5f1fb3ccbbd1	event:gta-seed-hunt-003	event	gta-seed-hunt-003	Кладоискатели: тайны старой виллы	📅 Новое мероприятие — Кладоискатели: тайны старой виллы\n\nМеста можно занять заранее.	fallback	2026-11-26 14:12:27.329212+00	\N	\N	p_event_gta-seed-hunt-003__promo_event	\N
8b1b0b55-deb9-4b3c-8d1a-7a1286a96809	event:gta-seed-secret-005	event	gta-seed-secret-005	Закрытая вечеринка на частной вилле	📅 Новое мероприятие — Закрытая вечеринка на частной вилле\n\nМеста можно занять заранее.	fallback	2026-11-26 14:12:27.375093+00	\N	\N	p_event_gta-seed-secret-005__promo_event	\N
0268593d-eeb9-4e75-aefb-19af6f670331	event:gta-seed-ww-004	event	gta-seed-ww-004	Вечер у Woody Weedpecker: акустика и огонь	📅 Новое мероприятие — Вечер у Woody Weedpecker: акустика и огонь\n\nМеста можно занять заранее.	fallback	2026-11-26 14:12:27.413361+00	\N	\N	p_event_gta-seed-ww-004__promo_event	\N
4eae31f2-89d4-4ea6-bd3d-cec1a1d136d4	event_soon:gta-seed-quad-001	event_soon	gta-seed-quad-001	Квадро-квест «Огни заката»	The user wants me to write a short Telegram post in Russian for a cannabis shop called "WoodyWeedPecker" on Koh Phangan island.\n\nKey constraints:\n- Persona: Woody, friendly cannabis shop assistant\n- Event: Квадро-квест «Огни заката» (Quadro-quest "Sunset Lights")\n- Time: Tomorrow, 16:00 - 18:30\n- Spots left: 8\n- Language: Russian\n- Max 4 short lines, max 900 characters\n- No invented facts (no prices, discounts, dates other than given, no effects)\n- No medical/healing promises\n- One emoji at start, max two total\n- End with one call to action to open the app\n- Return only text, no quotes, no explanations\n\nLet me draft:\n\n🌅 Завтра: Квадро-квест «Огни заката», 16:00 – 18:30.\nОсталось всего 8 мест.\nПоспеши и открой приложение.\n\nWait, need to check emoji count: 🌅 at start = 1 emoji. Total 1. Good.\n\nLines:\n1. 🌅 Завтра: Квадро-квест «Огни заката», 16:00 – 18:30.\n2. Осталось всего	model	2026-12-04 09:13:14.723782+00	\N	\N	p_event_gta-seed-quad-001__promo_event_soon	\N
08c105fe-ca61-4754-ae12-b4c9ab7de701	event_soon:f1d6886e-78a5-4a83-9776-a2a623ce1ddd	event_soon	f1d6886e-78a5-4a83-9776-a2a623ce1ddd	Test	⏰ Уже завтра — Test\n20:31	fallback	2026-12-05 13:43:14.712723+00	\N	\N	p_event_f1d6886e-78a5-4a83-9776-a2a623ce1ddd__promo_event_soon	https://media-good-time-agency-130-17-9-230.sslip.io/woody-media/uploads/f7dd8c61.webp
5bd1562a-8ad6-44d9-81bc-7ccf49f9fc67	event:f1d6886e-78a5-4a83-9776-a2a623ce1ddd	event	f1d6886e-78a5-4a83-9776-a2a623ce1ddd	Test	🌿 Новое мероприятие Test в WoodyWeedPecker	model	2026-12-05 13:43:14.752803+00	\N	\N	p_event_f1d6886e-78a5-4a83-9776-a2a623ce1ddd__promo_event	https://media-good-time-agency-130-17-9-230.sslip.io/woody-media/uploads/f7dd8c61.webp
dce5c356-45b7-48f3-8fa1-29624b3534b2	event:858dcd9e-3a12-4180-81e5-1acac2fa9d54	event	858dcd9e-3a12-4180-81e5-1acac2fa9d54	Barbecue 🍖 friends	📅 Новое мероприятие — Barbecue 🍖 friends\n\nМеста можно занять заранее.	fallback	2026-12-05 13:58:14.706281+00	\N	\N	p_event_858dcd9e-3a12-4180-81e5-1acac2fa9d54__promo_event	https://media-good-time-agency-130-17-9-230.sslip.io/woody-media/uploads/adfb2b01.webp
9fcdeeb3-d104-407f-8004-3993895ee509	event_soon:858dcd9e-3a12-4180-81e5-1acac2fa9d54	event_soon	858dcd9e-3a12-4180-81e5-1acac2fa9d54	Barbecue 🍖 friends	⏰ Уже завтра — Barbecue 🍖 friends\n16:20\nОсталось мест: 15.	fallback	2026-12-06 09:28:14.719914+00	\N	\N	p_event_858dcd9e-3a12-4180-81e5-1acac2fa9d54__promo_event_soon	https://media-good-time-agency-130-17-9-230.sslip.io/woody-media/uploads/adfb2b01.webp
9821664b-d8b1-4c2c-b5cc-5996302e71c0	event:bf59a240-76dc-4989-9940-e1d0b38c5e07	event	bf59a240-76dc-4989-9940-e1d0b38c5e07	Big NETWORKING	📅 Новое мероприятие — Big NETWORKING\n\nМеста можно занять заранее.	fallback	2026-12-10 08:56:23.958017+00	\N	\N	p_event_bf59a240-76dc-4989-9940-e1d0b38c5e07__promo_event	https://media-good-time-agency-130-17-9-230.sslip.io/woody-media/uploads/fc9615b7.jpeg
73b80129-d04c-4a04-af47-433e9e350da5	event_soon:bf59a240-76dc-4989-9940-e1d0b38c5e07	event_soon	bf59a240-76dc-4989-9940-e1d0b38c5e07	Big NETWORKING	⏰ Уже завтра — Big NETWORKING\n17:30\nОсталось мест: 30.	fallback	2026-12-10 10:40:52.678768+00	\N	\N	p_event_bf59a240-76dc-4989-9940-e1d0b38c5e07__promo_event_soon	https://media-good-time-agency-130-17-9-230.sslip.io/woody-media/uploads/fc9615b7.jpeg
efcd6abd-3b86-4137-b1a9-1a446590399c	event:eb99473c-8171-45d8-8261-b4dc3ad42eed	event	eb99473c-8171-45d8-8261-b4dc3ad42eed	🔥 Pre-party before Groovy Tunes Unclave!	📅 Новое мероприятие — 🔥 Pre-party before Groovy Tunes Unclave!\n\nМеста можно занять заранее.	fallback	2026-12-16 11:11:23.972417+00	\N	\N	p_event_eb99473c-8171-45d8-8261-b4dc3ad42eed__promo_event	https://media-good-time-agency-130-17-9-230.sslip.io/woody-media/uploads/04282b59.webp
4c643a74-3daa-409f-a226-58eacd8d50b0	event:e4973c1e-5aec-4fe5-8d40-1e1ce3bfbd19	event	e4973c1e-5aec-4fe5-8d40-1e1ce3bfbd19	Secret Villa Party 🌴🔒	📅 Новое мероприятие — Secret Villa Party 🌴🔒\n\nМеста можно занять заранее.	fallback	2026-12-16 11:29:19.624303+00	\N	\N	p_event_e4973c1e-5aec-4fe5-8d40-1e1ce3bfbd19__promo_event	\N
490ec773-9dcd-4e33-9e39-a87e7ba663d2	event:1e34f591-9cec-4593-afe6-b0208a0f4b7e	event	1e34f591-9cec-4593-afe6-b0208a0f4b7e	PHI LOOP e2e booking probe (safe to delete)	📅 Новое мероприятие — PHI LOOP e2e booking probe (safe to delete)\n\nМеста можно занять заранее.	fallback	2026-12-16 12:02:13.360805+00	\N	\N	p_event_1e34f591-9cec-4593-afe6-b0208a0f4b7e__promo_event	\N
89cf2141-966a-4791-8189-520f7b1c7e30	event:e8cae606-3487-4968-9f23-2db3703d855e	event	e8cae606-3487-4968-9f23-2db3703d855e	PHI e2e booking probe (safe to delete)	📅 Новое мероприятие — PHI e2e booking probe (safe to delete)\n\nМеста можно занять заранее.	fallback	2026-12-16 12:41:23.975452+00	\N	\N	p_event_e8cae606-3487-4968-9f23-2db3703d855e__promo_event	\N
64173b84-ccd1-46af-8b4c-dd899be410bd	event:b34fe117-a75f-4160-8c5f-ff0558b4e692	event	b34fe117-a75f-4160-8c5f-ff0558b4e692	PHI e2e photo-report probe (safe to delete)	📅 Новое мероприятие — PHI e2e photo-report probe (safe to delete)\n\nМеста можно занять заранее.	fallback	2026-12-16 13:56:23.970116+00	\N	\N	p_event_b34fe117-a75f-4160-8c5f-ff0558b4e692__promo_event	\N
2bc94083-a498-4656-b73f-c7ff06fefdde	event:1b744943-cc54-4b8a-a9b2-e1ffb5e17de2	event	1b744943-cc54-4b8a-a9b2-e1ffb5e17de2	E2E RU base	📅 Новое мероприятие — E2E RU base\n\nМеста можно занять заранее.	fallback	2026-12-16 20:41:23.998143+00	\N	\N	p_event_1b744943-cc54-4b8a-a9b2-e1ffb5e17de2__promo_event	\N
d5247353-9dd1-4849-8b84-0995f9fb096b	event_soon:eb99473c-8171-45d8-8261-b4dc3ad42eed	event_soon	eb99473c-8171-45d8-8261-b4dc3ad42eed	🔥 Pre-party before Groovy Tunes Unclave!	⏰ Уже завтра — 🔥 Pre-party before Groovy Tunes Unclave!\n20:00 – 22:00\nОсталось мест: 29.	fallback	2026-12-17 13:05:18.33475+00	\N	\N	p_event_eb99473c-8171-45d8-8261-b4dc3ad42eed__promo_event_soon	https://media-good-time-agency-130-17-9-230.sslip.io/woody-media/uploads/04282b59.webp
\.


--
-- Data for Name: quest_bookings; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.quest_bookings (id, quest_id, telegram_id, seats, status, idempotency_key, username, first_name, created_at) FROM stdin;
11e0f492-19dd-429b-9f73-4dc4eeffa628	gta-quest-beaches	8420420131	1	cancelled	quest_gta-quest-beaches_8420420131_1796478482736	\N	\N	2026-12-05 13:48:02.848123+00
7fa550dd-aafc-4ac0-a790-e8388571ea20	gta-quest-treasure	8420420131	1	cancelled	quest_gta-quest-treasure_8420420131_1796478479447	\N	\N	2026-12-05 13:47:59.562586+00
57376737-aac3-45f0-ac9e-7fca7a4320c6	gta-quest-quad	8420420131	1	cancelled	quest_gta-quest-quad_8420420131_1796478464077	\N	\N	2026-12-05 13:47:44.193766+00
a752b44a-f8e9-40a8-a906-8917b9a53bee	gta-quest-beaches	144022504	1	confirmed	quest_gta-quest-beaches_144022504_1797308678832	\N	\N	2026-12-15 04:24:38.960509+00
ae992c27-f320-4451-afe7-ec43c59f909b	gta-quest-treasure	144022504	1	confirmed	quest_gta-quest-treasure_144022504_1797308682036	\N	\N	2026-12-15 04:24:42.145988+00
cb9d3782-0fd2-44ab-9dfb-fa661c469b38	gta-quest-quad	144022504	1	confirmed	quest_gta-quest-quad_144022504_1797308684948	\N	\N	2026-12-15 04:24:45.057055+00
\.


--
-- Data for Name: quest_places; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.quest_places (id, name, category, lat, lon, description, image_url, is_available, created_at, updated_at) FROM stdin;
chaloklum-beach	Chaloklum Beach	beach	9.788000106811523	100.02899932861328	Long beach in a working fishing village on the north coast — a glimpse of authentic Thai island life. Shallow warm water, fresh seafood from local fishermen and zero party noise. Great base for day trips to Bottle Beach by longtail boat. The village has an old-school charm that the south coast has long lost.		f	2026-04-12 09:29:18.226009	2026-04-12 09:29:18.226009
haad-chao-phao	Haad Chao Phao	beach	9.72700023651123	100.0009994506836	The true hidden beach of western Koh Phangan — tucked behind a large palm grove with no big signs. Tropical tranquillity, clean sand, smooth sea entry without stones. A few beach bars and restaurants scattered along the shore. Much quieter than neighbouring beaches. Great for swimming and sunset watching.		f	2026-04-12 09:29:18.249468	2026-04-12 09:29:18.249468
thong-nai-pan-yai	Thong Nai Pan Yai	beach	9.760499954223633	100.06189727783203	Wide sandy beach with a local Thai vibe and laid-back beachfront restaurants. Less touristy than the northern bay. Excellent for long walks along the shore. The mountain road to get here is an adventure itself — stunning views along the way.	https://upload.wikimedia.org/wikipedia/commons/4/4f/Koh_Phangan_Hat_Thong_Nai_Pan_Yai.jpg	f	2026-04-12 09:29:18.201465	2026-04-12 09:29:18.201465
thong-sala-night-market	Thong Sala Night Market	restaurant	9.709799766540527	99.99369812011719	Daily night market in the island's main town. Dozens of stalls serving pad thai, som tam, grilled seafood and international food from 50-100 baht. The cheapest and most authentic eating experience on the island. Opens every evening around 5pm.		f	2026-04-12 09:29:18.351954	2026-04-12 09:29:18.351954
thong-nai-pan-noi	Thong Nai Pan Noi	beach	9.768899917602539	100.06719970703125	Beautiful crescent bay with soft white sand and upscale resorts on the northeast coast. Calmer and more refined than its bigger neighbor. Great restaurants and boutique hotels line the beach. The road in is steep but paved — worth the drive.		f	2026-04-12 09:29:18.196347	2026-04-12 09:29:18.196347
than-sadet-beach	Than Sadet Beach	beach	9.744999885559082	100.0780029296875	Stunning east coast hideaway about 300 metres long, separated by a freshwater stream from Than Sadet Waterfall. Deep enough for proper swimming unlike many of Phangan's shallow beaches. King Rama V loved this spot so much he visited over 10 times — his royal initials are carved into the rocks. Wild, remote and beautiful.		f	2026-04-12 09:29:18.2354	2026-04-12 09:29:18.2354
mae-haad-beach	Mae Haad Beach	beach	9.784700393676758	99.96160125732422	Sandy bar connecting the mainland to Koh Ma island — walk across at low tide! Amazing snorkeling with coral reefs and tropical fish on both sides of the sandbar. One of the most photographed spots on the island. Get there early for the best light.	https://upload.wikimedia.org/wikipedia/commons/thumb/4/4c/Mae_Haad_Beach_and_Ko_Ma.jpg/960px-Mae_Haad_Beach_and_Ko_Ma.jpg	f	2026-04-12 09:29:18.18665	2026-04-12 09:29:18.18665
salad-beach	Salad Beach	beach	9.776800155639648	99.9717025756836	Crystal-clear water and great snorkeling right off the shore. One of the best beaches on the northwest coast with a mix of budget and mid-range resorts. Calm waters year-round make it perfect for swimming. Try the beachfront restaurants for sunset dinner.	https://upload.wikimedia.org/wikipedia/commons/d/d9/HaadSaladbeach.jpg	f	2026-04-12 09:29:18.181279	2026-04-12 09:29:18.181279
bamboo-hut-market	Bamboo Hut	market	9.70009994506836	99.94609832763672	Bambu Huts near Thong Sala — our Sunday market shop with Woody merchandise, accessories, and exclusive island goods. Visit every Sunday to grab limited merch, meet the crew, and collect your weekly pirate mark! A must-stop for any treasure hunter.		f	2026-04-12 09:29:18.166286	2026-04-12 09:29:18.166286
bottle-beach	Bottle Beach	beach	9.781200408935547	100.04129791259766	Hidden paradise accessible only by longtail boat or a steep jungle trail. Crystal-clear turquoise water with almost no crowds — one of the best-kept secrets on the island. Bring your own food and water, there is a small restaurant. Best visited in the morning before the day-trip boats arrive.	https://upload.wikimedia.org/wikipedia/commons/thumb/6/69/Haad_Khuad.JPG/960px-Haad_Khuad.JPG	f	2026-04-12 09:29:18.171128	2026-04-12 09:29:18.171128
secret-beach	Secret Beach	beach	9.74940013885498	99.95770263671875	Tiny hidden beach tucked between rocks on the west coast. Quiet, untouched and rarely crowded even in peak season. Access through a rough trail — wear good shoes. Perfect for a private swim and peaceful afternoon.	https://upload.wikimedia.org/wikipedia/commons/thumb/0/02/Haad_Son_%28Secret_Beach%29%2C_Ko_Phangan_in_2023_1.jpg/960px-Haad_Son_%28Secret_Beach%29%2C_Ko_Phangan_in_2023_1.jpg	f	2026-04-12 09:29:18.191508	2026-04-12 09:29:18.191508
haad-son	Haad Son (Secret Beach)	beach	9.755999565124512	99.96199798583984	Small picturesque cove near Haad Yao known lovingly as Secret Beach. Shaded rocks for lounging, a beachside bar and shallow warm waters. A tiny hidden alcove beyond the boulders offers complete privacy. Arrive early morning or golden hour for the best experience. Not truly secret anymore — but still retains a peaceful, tucked-away magic.		f	2026-04-12 09:29:18.240185	2026-04-12 09:29:18.240185
haad-yuan	Haad Yuan	beach	9.689299583435059	100.07740020751953	Boat-access beach with jungle bars, trance music and a backpacker paradise vibe. Home to Eden Garden and other legendary party spots. Come for the day and stay for the night — or for weeks. Accessible only by longtail boat from Haad Rin.	https://upload.wikimedia.org/wikipedia/commons/f/fd/Koh_Phangan01.jpg	f	2026-04-12 09:29:18.211973	2026-04-12 09:29:18.211973
zen-beach	Zen Beach	beach	9.720600128173828	100.00160217285156	Secluded cove with calm turquoise water, perfect for swimming and snorkeling. Reached via a short trail from Haad Chao Phao. Virtually no development — just rocks, sand and sea. Ideal for a quiet afternoon away from everything.		f	2026-04-12 09:29:18.176243	2026-04-12 09:29:18.176243
leela-beach	Leela Beach	beach	9.685799598693848	100.06269836425781	Quiet escape just a 10-minute walk from the chaos of Haad Rin. Swimmable water, natural shade from the trees and rocks for climbing. Pirates Bar is right here with fire shows at night. The perfect balance between party and peace.		f	2026-04-12 09:29:18.206943	2026-04-12 09:29:18.206943
haad-yao	Haad Yao (Long Beach)	beach	9.751999855041504	99.96600341796875	One-kilometre stretch of golden sand on the west coast with crystal-clear water and a coral reef right offshore. One of the best snorkeling beaches on the island — bring your own gear. Spectacular sunsets every evening with beachfront restaurants and cocktail bars. Popular with families and couples seeking a quieter alternative to Haad Rin.		f	2026-04-12 09:29:18.221374	2026-04-12 09:29:18.221374
haad-thong-reng	Haad Thong Reng	beach	9.739999771118164	100.08000183105469	Small hidden beach accessible from Than Sadet Beach via a rickety wooden bridge and a jungle trail. Perfect for adventurous souls who want a beach completely to themselves. No facilities, no development — just sand, rocks and sea. Bring water and snacks. The short hike to get here is part of the charm.		f	2026-04-12 09:29:18.24467	2026-04-12 09:29:18.24467
haad-khom	Haad Khom (Coconut Beach)	beach	9.781999588012695	100.04199981689453	The real secret beach of Koh Phangan. Short drive east from Chaloklum — no signs, no obvious parking. Crystal-clear water with excellent snorkeling right off the shore. Almost completely undeveloped with just a few rustic guesthouses. The lack of crowds makes it magical — pure Robinson Crusoe vibes.		f	2026-04-12 09:29:18.230545	2026-04-12 09:29:18.230545
koh-raham	Koh Raham	restaurant	9.716300010681152	99.9613037109375	Treehouse restaurant built on rocks overlooking the sea on the west coast. Fresh seafood, cocktails and an atmosphere you will not find anywhere else. Access by a short trail near Haad Son. Arrive before sunset — the views are magical.		t	2026-04-12 09:29:18.318111	2026-04-12 09:29:18.318111
dom-sila-viewpoint	Dom Sila Viewpoint	viewpoint	9.724100112915039	100.02179718017578	Rocky outcrop with breathtaking sunset views over the west coast and Ang Thong Marine Park in the distance. Less visited than other viewpoints, which makes it special. The rocky terrain requires caution but the views are absolutely worth it.	https://upload.wikimedia.org/wikipedia/commons/thumb/9/94/Panoramic_view_of_the_southwest_of_Ko_Pha_Ngan.jpg/960px-Panoramic_view_of_the_southwest_of_Ko_Pha_Ngan.jpg	t	2026-04-12 09:29:18.279526	2026-04-12 09:29:18.279526
karma-kafe	Karma Kafe	restaurant	9.721500396728516	100.00199890136719	Organic vegan cafe in the heart of Sri Thanu yoga village. Smoothie bowls, raw cakes and cold-pressed juices. Popular gathering spot for the wellness and yoga community. Beautiful open-air seating area surrounded by tropical plants.		t	2026-04-12 09:29:18.347227	2026-04-12 09:29:18.347227
bottle-beach-viewpoint	Bottle Beach Viewpoint	viewpoint	9.778499603271484	100.03800201416016	Stunning panoramic view over Bottle Beach from the jungle trail between Chaloklum and the beach. The hike takes about 30 minutes — steep but rewarding. Bring water and watch your step on the rocks. One of the best photo spots on the island.		f	2026-04-12 09:29:18.26999	2026-04-12 09:29:18.26999
bubbas-roastery	Bubba's Roastery	restaurant	9.700300216674805	100.01840209960938	The island's best specialty coffee roasted in-house. All-day brunch menu with avocado toast, acai bowls and fresh juices. Popular with digital nomads and yoga crowd. Air-conditioned interior with fast WiFi.		f	2026-04-12 09:29:18.333086	2026-04-12 09:29:18.333086
beach-garden	Beach Garden	restaurant	9.769000053405762	100.06700134277344	Romantic fusion restaurant at Thong Nai Pan Noi serving European and East Asian cuisine. Fresh sushi, gourmet steak, juicy seafood, cheese platters and a range of Thai dishes. Candlelit beachfront tables with waves as your soundtrack. One of the best date-night restaurants on the island. Reservations essential.		f	2026-04-12 09:29:18.370674	2026-04-12 09:29:18.370674
top-rock-bar	Top Rock Bar	viewpoint	9.720000267028809	99.98500061035156	Hilltop bar and viewpoint rivalling Amsterdam Bar for the best sunset on the island. Perched on rocks with panoramic views of the west coast. Cocktails, Thai food and a relaxed atmosphere. The sunset light show is mesmerizing — reds, oranges and purples reflected on the sea. Less crowded than Amsterdam Bar on most nights.		f	2026-04-12 09:29:18.313058	2026-04-12 09:29:18.313058
secret-mountain	Secret Mountain	viewpoint	9.711999893188477	99.98660278320312	Hidden viewpoint deep in the jungle near Thong Sala. The trail is unmarked and challenging — ask locals for directions. At the top you get a sweeping view of the western coastline. A real off-the-beaten-path adventure for explorers.		f	2026-04-12 09:29:18.28899	2026-04-12 09:29:18.28899
wai-nam-beach	Wai Nam Beach	beach	9.685999870300293	100.08200073242188	Tiny secluded bay with just a 100-metre sand strip. An adventure beach requiring a boat or hike to reach. Complete solitude in a tropical setting — bring everything you need. No facilities, no people, no noise. One of the last truly wild beaches on the island.		f	2026-04-12 09:29:18.265306	2026-04-12 09:29:18.265306
romanzo-tropicale	Romanzo Tropicale	restaurant	9.739999771118164	100.0199966430664	Authentic Italian restaurant run by a chef from Naples. Handmade pasta, wood-fired pizza and homemade tiramisu. Beautiful garden setting with sunset views. One of the best date-night spots on the island.		f	2026-04-12 09:29:18.337766	2026-04-12 09:29:18.337766
bluerama-viewpoint	Bluerama Viewpoint	viewpoint	9.765000343322754	100.05500030517578	Commercial viewpoint near Thong Nai Pan with a famous infinity pool and dramatic cliff-edge photo spots. Pay 300 THB for access to the pool and viewing platforms. The views over the east coast bays are spectacular. Popular on Instagram — come early to avoid crowds. Also has a cafe and bar with cocktails.		f	2026-04-12 09:29:18.30316	2026-04-12 09:29:18.30316
phasawan-viewpoint	Phasawan Viewpoint	viewpoint	9.717599868774414	100.01679992675781	Hilltop viewpoint with 360-degree views of the island and the Gulf of Thailand. Accessible by scooter via a steep road — 4WD recommended in wet season. Popular for sunrise and sunset. There is a small cafe at the top.		f	2026-04-12 09:29:18.274837	2026-04-12 09:29:18.274837
niras-home-bakery	Nira's Home Bakery	restaurant	9.713399887084961	99.9906005859375	Island institution operating since 1985 in Thong Sala. Legendary cakes, fresh bread and strong Thai coffee. A piece of old Koh Phangan before the tourists arrived. Stop here for breakfast before exploring the island.		f	2026-04-12 09:29:18.34249	2026-04-12 09:29:18.34249
mojos	Mojo's	restaurant	9.784700393676758	99.9749984741211	Best burgers on the island in the laid-back fishing village of Chaloklum. Craft beers, loaded fries and a chill garden atmosphere. Run by a friendly expat couple. A must-stop if you are exploring the north coast.		f	2026-04-12 09:29:18.356597	2026-04-12 09:29:18.356597
malibu-beach	Malibu Beach	beach	9.789999961853027	100.01599884033203	Small calm bay near Chaloklum on the north coast. Shallow turquoise water perfect for paddling and swimming. Less known than its neighbours — often you will have it almost to yourself. A couple of small resorts and a restaurant. Great launching point for snorkeling at nearby reefs.		f	2026-04-12 09:29:18.25436	2026-04-12 09:29:18.25436
lalcove	L'Alcove	restaurant	9.746600151062012	99.97579956054688	Upscale French bistro with an impressive wine list of 60+ labels. Sunset views over the Gulf of Thailand from the terrace. The duck confit and crème brûlée are legendary. Reservations recommended for dinner.		f	2026-04-12 09:29:18.322712	2026-04-12 09:29:18.322712
khao-ra	Khao Ra Summit	viewpoint	9.760000228881836	100.03500366210938	The highest peak on Koh Phangan at 627 metres. The toughest hike on the island — 1.5 hours through dense jungle, along streams and up steep rock faces. The panoramic views from the top are jaw-dropping: the entire north coast, Chaloklum bay, and on clear days the neighbouring islands. Start early to avoid the heat. Hire a guide at Khao Ra Bungalows at the trailhead.		f	2026-04-12 09:29:18.293924	2026-04-12 09:29:18.293924
hin-kong-beach	Hin Kong Beach	beach	9.71500015258789	99.98799896240234	Low-key west coast beach popular with the Sri Thanu yoga and wellness crowd. Beautiful sunsets every evening. Home to the famous Jam Bar with live music sessions. Rocky in places but has nice sandy stretches for swimming. Several health-conscious cafes and bars along the beachfront road.		f	2026-04-12 09:29:18.260799	2026-04-12 09:29:18.260799
haad-yuan-viewpoint	Haad Yuan Viewpoint	viewpoint	9.6850004196167	100.0719985961914	Elevated viewpoint on the jungle trail from Haad Rin to Haad Yuan beach. The first 20 minutes are steep but after that the trail flattens out with incredible coastal views. The viewpoint overlooks the wild east coast with its hidden bays and jungle cliffs. Total hike about 2.5 hours including the viewpoint. Worth starting early — bring water.		f	2026-04-12 09:29:18.298653	2026-04-12 09:29:18.298653
fishermans-restaurant	Fisherman's Restaurant	restaurant	9.696700096130371	100.0302963256836	Fresh seafood served on converted fishing boats at the pier in Baan Tai. Choose your fish from the display and they cook it however you like. Authentic Thai fishing village atmosphere. Great value for the quality.		f	2026-04-12 09:29:18.327358	2026-04-12 09:29:18.327358
eat-co	Eat.Co	restaurant	9.720000267028809	100.00499725341797	Plant-based paradise in Sri Thanu with an extensive menu of creative vegan dishes. Smoothie bowls, salads, vegan sushi and incredible raw desserts. The vegan snickers smoothie bowl is a cult favourite. Two locations — Sri Thanu and Thong Sala. Great for digital nomads with fast WiFi and comfortable seating.		t	2026-04-12 09:29:18.38902	2026-04-12 09:29:18.38902
rasta-home	Rasta Home	bar	9.736300468444824	99.9801025390625	Colorful reggae bar hidden in the jungle between Sri Thanu and Haad Yao. Live music on weekends, hammocks and a bonfire on cool nights. The cocktails are strong and cheap. A real community hangout away from the tourist strip.		t	2026-04-12 09:29:18.416583	2026-04-12 09:29:18.416583
eden-bar	Eden Bar	bar	9.689299583435059	100.0801010131836	Hidden beach bar accessible only by boat to Haad Yuan. Trance and chill-out music, hammocks in the trees and a jungle party vibe. One of the original backpacker spots on the island. Stay for the night — the bungalows are basic but the experience is priceless.		f	2026-04-12 09:29:18.422122	2026-04-12 09:29:18.422122
grasshopper-beach-bar	Grasshopper Beach Bar	bar	9.720600128173828	100.00360107421875	Beachfront bar on Haad Chao Phao with fire shows and chill electronic music. Cushions on the sand, cocktails at sunset and a mellow atmosphere. The fire dancers perform nightly around 9pm. Perfect for a romantic evening.		f	2026-04-12 09:29:18.426746	2026-04-12 09:29:18.426746
wat-sri-thanu	Wat Sri Thanu	temple	9.72700023651123	99.97200012207031	Small but beautifully ornate temple in the heart of Sri Thanu yoga village. Intricate gold and mosaic decorations on the main hall. A quiet spot for meditation surrounded by the island's wellness community. Walk here from the beach in 5 minutes.	https://upload.wikimedia.org/wikipedia/commons/thumb/b/b0/Sri_Thanu_beach%2C_Koh_Phangan%2C_Thailand_2.jpg/960px-Sri_Thanu_beach%2C_Koh_Phangan%2C_Thailand_2.jpg	f	2026-04-12 09:29:18.49156	2026-04-12 09:29:18.49156
wat-chaloklum	Wat Chaloklum	temple	9.783499717712402	99.98100280761719	Elegant white and gold temple in the charming fishing village of Chaloklum. Beautiful Naga staircase and intricate Thai architecture. The monks are friendly and welcoming to visitors. Combine with a visit to Chaloklum's seafood restaurants.	https://upload.wikimedia.org/wikipedia/commons/thumb/9/9f/Koh_Phangan%2C_Thailand-WatChaloklum_%283%29.JPG/960px-Koh_Phangan%2C_Thailand-WatChaloklum_%283%29.JPG	f	2026-04-12 09:29:18.48208	2026-04-12 09:29:18.48208
tiki-beach-bar	Tiki Beach	bar	9.753000259399414	99.96700286865234	Popular beachfront bar on Haad Yao with a solid reputation (4.4 stars, 600 reviews). Sunset cocktails, Thai food and live music some evenings. The beach setting with swaying palms and golden sand makes every drink taste better. Great for families by day, couples by night.		f	2026-04-12 09:29:18.445518	2026-04-12 09:29:18.445518
jam-bar	The Jam Bar	bar	9.715499877929688	99.98899841308594	Dream destination for musicians on Hin Kong Beach with instruments at hand for jamming sessions. Bamboo-and-thatch hangout with rugs right on the sand. Cool mix of locals, expats and travellers. Arguably the best live jam sessions on the island with amazing international and local artists. Open Sunday 8pm-1am and Thursday 7pm-1am.		f	2026-04-12 09:29:18.436012	2026-04-12 09:29:18.436012
saturday-walking-street	Saturday Walking Street Market	restaurant	9.709500312805176	99.99400329589844	Weekend market on the main street of Thong Sala with food stalls, crafts, live music and a festival atmosphere. Fusion of traditional Thai treats with international cuisine. Grilled seafood, fresh spring rolls, coconut ice cream and much more. Great for an evening stroll and sampling different foods. Opens every Saturday from 4pm.		f	2026-04-12 09:29:18.407213	2026-04-12 09:29:18.407213
pura-vida-cafe	Pura Vida Cafe	restaurant	9.718000411987305	100.00199890136719	The best breakfast spot on the island. Pancake stacks, acai bowls, smashed avocado toast and specialty coffee. Beautiful open-air cafe with a boho tropical vibe. Popular with the yoga crowd from Sri Thanu. Come hungry — the portions are generous and everything is made fresh. Also serves great smoothies and cold-pressed juices.		f	2026-04-12 09:29:18.38448	2026-04-12 09:29:18.38448
coral-bar	Coral Bar	bar	9.782500267028809	100.04299926757812	Charming beach bar on the pristine sands of Haad Khom with the best mojitos on the island. Refreshing shakes, juices and cocktails served right on the beach. The laid-back island vibe is strong here — shoes off, hammock swinging, ocean waves. One of the most peaceful bar settings on Koh Phangan.		f	2026-04-12 09:29:18.441002	2026-04-12 09:29:18.441002
ban-sabaii	Ban Sabaii Cocktail Bar	bar	9.696999549865723	100.0260009765625	Signature cocktail bar rated 4.7 stars — one of the highest-rated bars on the island. Creative cocktails crafted with fresh local ingredients. Cozy atmosphere with stylish decor. The bartenders know their craft — try their signature creations. Perfect for a sophisticated pre-dinner drink or a nightcap.		f	2026-04-12 09:29:18.450154	2026-04-12 09:29:18.450154
worlds-end-cafe	World's End Cafe	restaurant	9.786999702453613	100.0270004272461	Charming little cafe right by the pier in Chaloklum fishing village. Famous for Mexican breakfast burritos packed with eggs, veggies, bacon and refried beans. Gooey homemade brownies for dessert. Most food 100-200 baht. The kind of place where you stop for one coffee and end up staying all morning.		f	2026-04-12 09:29:18.393513	2026-04-12 09:29:18.393513
pantip-market	Pantip Market (Thong Sala)	restaurant	9.71049976348877	99.99299621582031	Street food chaos in the best possible way, right in Thong Sala town centre near the ferry. BBQ fish for 80 baht, BBQ chicken for 60 baht, mango salad, pad thai, som tam and dozens more dishes. The cheapest eating on the island. Opens every evening — best around 6-7pm when everything is freshly cooked. A must-do authentic Thai food experience.		f	2026-04-12 09:29:18.402552	2026-04-12 09:29:18.402552
orion-cafe	Orion Cafe	restaurant	9.722000122070312	99.99849700927734	Holistic healing centre restaurant in Sri Thanu with delicious detox and vegan options. Wonderful sea view and relaxing atmosphere. The veggie buffet is one of the best meals on the island — all you can eat for 250 baht. Also serves fresh juices, herbal teas and raw cakes. Connected to Orion Healing Centre.		f	2026-04-12 09:29:18.397922	2026-04-12 09:29:18.397922
mama-poohs-kitchen	Mama Pooh's Kitchen	restaurant	9.699999809265137	100.0250015258789	Soul food at its finest — loyal visitors say they literally eat here every day. The food is described as "full of love and magic." Mama Pooh cooks traditional Thai dishes with a personal touch that turns every meal into something special. Tiny, humble spot that feels like eating at your Thai grandma's house. Cash only, dirt cheap, incredible flavours.		f	2026-04-12 09:29:18.375451	2026-04-12 09:29:18.375451
lost-paradise	Lost Paradise Restaurant	restaurant	9.675000190734863	100.06400299072266	Best restaurant in Haad Rin town with excellent BBQ specialities and very good value for money. Fresh seafood, international cuisine and Thai classics. Great spot for pre-Full Moon dinner or a quiet meal on non-party nights. The BBQ platters are legendary. Friendly staff and fast service.		f	2026-04-12 09:29:18.379957	2026-04-12 09:29:18.379957
chinese-temple	Guanyin Temple	temple	9.756500244140625	99.96369934082031	Colorful Chinese Goddess of Mercy temple with a multi-level pagoda rising from the jungle. Incredible 360-degree panoramic views from the top. The ornate decorations and dragon statues are a photographer's dream. Free entry and rarely crowded.		f	2026-04-12 09:29:18.477682	2026-04-12 09:29:18.477682
ang-thong-viewpoint	Ang Thong Marine Park View	nature	9.78499984741211	99.95800018310547	Viewpoint on the northwest tip of the island looking out toward Ang Thong Marine Park — 42 limestone islands on the horizon. Best at sunset when the islands glow orange. Combine with a visit to Mae Haad Beach and Koh Ma nearby.		f	2026-04-12 09:29:18.528627	2026-04-12 09:29:18.528627
wat-nai	Wat Nai	temple	9.697999954223633	100.03500366210938	Hidden gem tucked inside a coconut plantation near Baan Tai. Very peaceful and rarely visited by tourists. Traditional Thai temple architecture surrounded by palm trees. A glimpse of old Koh Phangan life before tourism.		f	2026-04-12 09:29:18.496013	2026-04-12 09:29:18.496013
wat-khao-tham	Wat Khao Tham	temple	9.69480037689209	100.04080200195312	Buddhist meditation retreat offering 10-day silent Vipassana courses. Perched on giant boulders with stunning views over Baan Tai. Even if you do not do a retreat, the climb to the top is worth it for the view. Founded by an Australian-American couple in the 1980s.	https://upload.wikimedia.org/wikipedia/commons/thumb/e/e1/Koh_Phangan%2C_Thailand-WatKhaoTam_%282%29.JPG/960px-Koh_Phangan%2C_Thailand-WatKhaoTam_%282%29.JPG	f	2026-04-12 09:29:18.473044	2026-04-12 09:29:18.473044
wat-ruese-pa-saeng-tham	Wat Ruese Pa Saeng Tham	temple	9.758000373840332	99.96600341796875	Hidden forest temple near Guanyin Temple with countless small Buddha statues scattered among the trees. A mystical atmosphere unlike any other temple on the island. The jungle setting makes it feel like discovering ancient ruins. Very few tourists know about this place.		f	2026-04-12 09:29:18.514553	2026-04-12 09:29:18.514553
wat-rat-charoen	Wat Rat Charoen	temple	9.711999893188477	99.99400329589844	The main town temple in Thong Sala and an active Buddhist community center. Traditional ceremonies and festivals throughout the year. The golden stupa is illuminated beautifully at night. Walk here from the pier in 10 minutes.		f	2026-04-12 09:29:18.51007	2026-04-12 09:29:18.51007
heaven-bar	The Heaven Bar	bar	9.753999710083008	99.96800231933594	Cozy and friendly beach bar on the west coast offering sunset drinks, cool music and beach BBQ seafood evenings. Welcoming atmosphere that makes every visit feel special. The cocktails are well-made and fairly priced. Fire show performances on selected nights. A locals' favourite that stays under the tourist radar.		f	2026-04-12 09:29:18.459341	2026-04-12 09:29:18.459341
than-sadet-waterfall	Than Sadet Waterfall	nature	9.735199928283691	100.04630279541016	Royal waterfall in Than Sadet National Park with multiple cascading tiers and natural swimming pools. Thai kings have visited this waterfall for over a century — their initials are carved in the rocks. The trail follows the river through pristine jungle. Entry fee 100 baht.	https://upload.wikimedia.org/wikipedia/commons/thumb/5/58/Than_sadet_koh_phangan.jpg/900px-Than_sadet_koh_phangan.jpg	f	2026-04-12 09:29:18.519151	2026-04-12 09:29:18.519151
wang-sai-waterfall	Wang Sai Waterfall	nature	9.729999542236328	100.01000213623047	Waterfall with a zipline adventure and a swimming hole surrounded by jungle. More of a fun activity than a nature hike — great for families and groups. The zipline crosses above the waterfall pool. Located in the center of the island near several temples.		f	2026-04-12 09:29:18.533624	2026-04-12 09:29:18.533624
sound-garden	Sound Garden	bar	9.710000038146973	99.99199676513672	Music-focused bar rated 4.7 stars in Thong Sala area. Quality sound system playing curated electronic and world music. Garden setting with comfortable seating and warm lighting. Popular with audiophiles and music lovers. Regular DJ nights and live performances. The vibe is refined without being pretentious.		f	2026-04-12 09:29:18.463854	2026-04-12 09:29:18.463854
full-moon-party	Full Moon Party	club	9.67490005493164	100.06559753417969	The legendary monthly beach rave that put Koh Phangan on the map. Up to 30,000 people dance on Haad Rin beach from dusk till dawn with neon paint, fire shows and bass-heavy sound systems. Runs every full moon since 1985. Get there by 10pm — the party peaks around 2-4am.	https://upload.wikimedia.org/wikipedia/commons/thumb/e/ee/Hat_Rin_from_above.jpg/960px-Hat_Rin_from_above.jpg	f	2026-04-12 09:29:18.567805	2026-04-12 09:29:18.567805
sail-rock	Sail Rock (Hin Bai)	nature	9.819999694824219	100.05999755859375	Thailand's premier dive site — a massive granite pinnacle rising from the sea floor to 15m above the surface, located between Koh Phangan and Koh Tao. Teeming with marine life: barracudas, groupers, snappers and even whale sharks during season. The vertical chimney swim-through is world-famous. Book a day trip from any dive shop on the island.		f	2026-04-12 09:29:18.557823	2026-04-12 09:29:18.557823
pho-darng-waterfall	Pho Darng Waterfall	nature	9.727999687194824	100.02799987792969	Unique waterfall made up of several cascades flowing through a rocky basin with all sorts of little nooks and crannies. Completely free to visit with a convenient paved parking lot right across the road. Less famous than Phaeng but equally beautiful. Great for a quiet swim in natural rock pools without the tourist crowds.		f	2026-04-12 09:29:18.553156	2026-04-12 09:29:18.553156
wat-samai-kongkha	Wat Samai Kongkha	temple	9.718000411987305	100.00800323486328	Active monastery near the hospital in Thong Sala. Daily rituals and chanting in the morning. Local monks are happy to chat about Buddhism and Thai culture. A meaningful experience beyond the typical tourist trail.		f	2026-04-12 09:29:18.500713	2026-04-12 09:29:18.500713
phaeng-waterfall	Phaeng Waterfall	nature	9.724100112915039	100.0239028930664	The most accessible waterfall on the island with a viewpoint trail through the jungle canopy. Two tiers of falls with swimming holes below. The upper viewpoint offers panoramic views of the south coast. Best visited after rain when the water flows strongest.	https://upload.wikimedia.org/wikipedia/commons/thumb/7/7c/Phaeng_Waterfall_5.jpg/960px-Phaeng_Waterfall_5.jpg	f	2026-04-12 09:29:18.524106	2026-04-12 09:29:18.524106
paradise-waterfall	Paradise Waterfall	nature	9.734999656677246	100.02999877929688	One of the best swimming spots on Koh Phangan. A trail runs alongside the falls leading to upper levels where water flows down through a rocky ravine. The pools at the base are clean, refreshing and perfect for a dip. Less crowded than Phaeng Waterfall. Best visited after rain when the flow is strongest — July to October is prime time.		f	2026-04-12 09:29:18.538288	2026-04-12 09:29:18.538288
jade-buddha-temple	Jade Buddha Temple	temple	9.72599983215332	100.0199966430664	Jungle temple hidden in the forest near Phaeng Waterfall. Houses a beautiful jade Buddha statue in a peaceful meditation hall. Combine with a visit to the waterfall and viewpoint trail. The road in is rough but the serenity is worth it.		f	2026-04-12 09:29:18.5057	2026-04-12 09:29:18.5057
eden-garden-party	Eden Garden	club	9.689000129699707	100.0780029296875	Jungle party venue at Haad Yuan beach accessible only by boat. Trance, chill-out and psychedelic vibes in a tropical garden setting. The original backpacker party spot from the 90s. Parties run sporadically — ask around at Haad Rin for the schedule.		t	2026-04-12 09:29:18.602723	2026-04-12 09:29:18.602723
guys-bar	Guy's Bar	bar	9.67490005493164	100.06500244140625	Legendary Haad Rin bar and the spiritual heart of the Full Moon Party. Open every night with DJs spinning on the beach. Even on non-party nights the atmosphere is electric. The birthplace of the Full Moon Party tradition since the 1980s.		f	2026-04-12 09:29:18.431558	2026-04-12 09:29:18.431558
half-moon-festival	Half Moon Festival	club	9.694999694824219	100.04499816894531	Bi-monthly jungle party in Ban Khai with world-class DJs, UV-lit forests and multiple stages. Smaller and more curated than Full Moon. The jungle setting with neon decorations is unforgettable. Tickets available in advance — runs on the half moon dates.		f	2026-04-12 09:29:18.572739	2026-04-12 09:29:18.572739
infinity-beach-club	Infinity Beach Club	club	9.675000190734863	100.06400299072266	Haad Rin beach club with pool parties and bass-heavy music. Modern venue with a pool right on the beach. Popular for daytime pool parties and pre-Full Moon warm-ups. Drink deals and guest DJs on weekends.		f	2026-04-12 09:29:18.612182	2026-04-12 09:29:18.612182
jungle-experience	Jungle Experience	club	9.699999809265137	100.02999877929688	Open-air jungle rave among ancient trees with UV art installations and psytrance to techno across multiple stages. One of the most unique party experiences in Southeast Asia. Runs monthly — check the schedule. The jungle acoustics create an otherworldly atmosphere.		f	2026-04-12 09:29:18.577476	2026-04-12 09:29:18.577476
waterfall-festival	Waterfall Festival	club	9.692000389099121	100.03800201416016	Epic party built around Sramanora Waterfall in the Ban Kai jungle. 4 stages: Main Stage (house, melodic techno), Sky Stage (hip hop, R&B), Secret Stage (psytrance), and Panorama Stage (afrobeat with a natural pool viewpoint). Runs 2 days before and after Full Moon. The waterfall dancefloor surrounded by giant boulders is surreal. Wear sneakers — 10min jungle hike to get in. ~600 THB entry with free drink.		f	2026-04-12 09:29:18.636299	2026-04-12 09:29:18.636299
sabaii-bay	Sabaii Bay Beach Club	club	9.697999954223633	100.0199966430664	Chill beach club in Baan Tai with sunset cocktails and weekend DJ sessions. More relaxed than the Haad Rin scene — perfect for those who want music without madness. Beautiful beachfront setting with bean bags and fire pits. Great food menu too.		f	2026-04-12 09:29:18.621712	2026-04-12 09:29:18.621712
samsara-beach-club	Samsara Beach Club	club	9.696999549865723	100.0250015258789	Upscale beachfront club with infinity pool, sunset sessions and international DJs. The most polished party venue on the island. Day-to-night concept — pool party by day, dance floor by night. Cocktails are pricier but the production quality matches Ibiza.		f	2026-04-12 09:29:18.597894	2026-04-12 09:29:18.597894
sandcastle	Sandcastle	club	9.673999786376953	100.06600189208984	Club, bar and lounge with indoor and outdoor areas in the heart of Haad Rin. A solid nightclub option right in the Full Moon Party zone. Good sound system, varied music from house to hip hop. Open most nights — not just during Full Moon. The rooftop area has decent views of the beach action.		f	2026-04-12 09:29:18.654736	2026-04-12 09:29:18.654736
secret-garden-party	Secret Garden Party	club	9.729999542236328	100.01000213623047	Hidden jungle venue for small, intimate full moon afterparties and special events. Word-of-mouth only — ask around at the right bars. The vibe is underground, friendly and free-spirited. A throwback to the original Koh Phangan party scene.		f	2026-04-12 09:29:18.631584	2026-04-12 09:29:18.631584
black-moon-culture	Black Moon Culture	club	9.697999954223633	100.04000091552734	Monthly black moon party deep in the Ban Khai jungle. Heavy bass, techno and drum & bass across 3 stages. The atmosphere is dark, raw and immersive. Smaller than Half Moon — feels more like a secret gathering. Check dates locally.		f	2026-04-12 09:29:18.587747	2026-04-12 09:29:18.587747
cult-club	Cult Club	club	9.734999656677246	100.00499725341797	Weekly outdoor jungle party next to a beautiful waterfall at Haad Chao Phao. Excellent sound system blasting beats with cool lights, fog and UV neon decorations. Fire and sparkler performers between sets. Well-organised so it never feels too crowded. Multiple bars serving drinks. One of the most beloved regular parties on the island — "my lovely club" say the locals.		f	2026-04-12 09:29:18.659449	2026-04-12 09:29:18.659449
shiva-moon	Shiva Moon	club	9.70199966430664	100.0250015258789	Underground jungle party with dark psy, tribal beats and a devoted following. The most hardcore of the island's jungle parties. Small, intense and not for beginners. Runs on the Shiva Moon dates — check locally for schedules.		f	2026-04-12 09:29:18.582871	2026-04-12 09:29:18.582871
stona-jungle-club	Stona Jungle Club	club	9.704999923706055	100.03500366210938	Deep jungle sanctuary for progressive psytrance and underground electronic music. Hosts festivals and private events with international lineups. The setting is raw and immersive — deep in the jungle with minimal infrastructure, maximum atmosphere. Not for mainstream party seekers. Stona is where the real psychedelic community gathers on Phangan.		f	2026-04-12 09:29:18.678474	2026-04-12 09:29:18.678474
retro-mountain	Retro Mountain Jungle Club	club	9.721799850463867	100.03829956054688	One-of-a-kind jungle hilltop club with spectacular panoramic views, jungle-top pools and next-level parties. House, indie dance, tech and hard techno across multiple areas. Home base for Happy People, Sacred Moon, Kover Crew and other top Phangan promo groups. Full Moon afterparties here are legendary. 20 min from Thongsala, 15 min from Haad Rin.		f	2026-04-12 09:29:18.65017	2026-04-12 09:29:18.65017
pirates-bar	Pirates Bar	club	9.718000411987305	100.06500244140625	Beach bar at Leela Beach with nightly fire dancing shows and reggae vibes. One of the most atmospheric bars on the island. Sit on the rocks and watch fire dancers perform against the ocean backdrop. Free shows every night around 9pm.		f	2026-04-12 09:29:18.626582	2026-04-12 09:29:18.626582
oxa-beach-club	Oxa Beach Club	club	9.677000045776367	100.06700134277344	Beach and jungle club near Haad Rin playing techno and house music. Modern sound system and lighting. Popular pre-party and after-party spot for Full Moon events. Open most weekends with rotating international DJs.		f	2026-04-12 09:29:18.607548	2026-04-12 09:29:18.607548
loi-lay-floating-bar	Loi Lay Floating Bar	club	9.696999549865723	100.02799987792969	Floating bar built on the sea in Baan Tai with fire shows, DJ sets and cocktails every night. The most Instagrammable nightlife spot on the island. Watch fire dancers while sitting on cushions over the water. No cover charge — just show up and enjoy.		f	2026-04-12 09:29:18.592375	2026-04-12 09:29:18.592375
ku-club	KU Club	club	9.696000099182129	100.03500366210938	Open-air discotheque right on Baan Tai Beach with international resident DJs bringing different music styles every night. Food, drinks, ping pong tables and affordable prices make it a local favourite. Easily the best casual place to party on a random weeknight. No dress code, no attitude — just good vibes on the sand.		f	2026-04-12 09:29:18.640824	2026-04-12 09:29:18.640824
hollystone	Hollystone	club	9.694000244140625	100.04199981689453	Jungle party venue with one of the highest ratings on the island (4.7 stars, 600+ reviews). Professional sound and lighting in a natural jungle amphitheatre setting. House, techno and progressive vibes. Regular events with quality production. The atmosphere hits different when you are dancing in a jungle clearing under the stars. Check their schedule — runs multiple times per month.		t	2026-04-12 09:29:18.683153	2026-04-12 09:29:18.683153
cactus-bar	Cactus Bar	club	9.67199993133545	100.06600189208984	One of the most famous bars on Haad Rin Beach and a classic Full Moon Party warm-up spot. Pumping EDM, fire shows and cheap buckets. The crowd builds from 10pm and peaks before the main beach party kicks off. Even on regular nights it is one of the liveliest spots in Haad Rin. Iconic party bar — everyone passes through Cactus at least once.		f	2026-04-12 09:29:18.669263	2026-04-12 09:29:18.669263
drop-in-bar	Drop In Bar	club	9.67300033569336	100.06649780273438	Legendary Haad Rin beach bar and one of the original Full Moon Party venues. Mix of black music, pop, hip hop alongside the usual EDM — more varied than most beach bars. Fire shows, glow paint stations and bucket deals. Has been a Haad Rin institution for decades. The vibe is raw, sweaty and unforgettable — pure backpacker energy.		f	2026-04-12 09:29:18.67402	2026-04-12 09:29:18.67402
coco-yard	Coco Yard	club	9.710000038146973	100.0199966430664	Cozy jungle bar and camping spot blending soulful electronic music, local art and jungle atmosphere. Events feature carefully curated lineups with deep house, ambient and organic sounds. The intimate scale makes every event feel special. Also offers camping — fall asleep to jungle sounds after dancing. A hidden gem that locals love.		f	2026-04-12 09:29:18.708469	2026-04-12 09:29:18.708469
beach-yoga-sri-thanu	Beach Yoga Sri Thanu	yoga	9.722999572753906	99.99400329589844	Sunrise yoga sessions right on Sri Thanu beach — mat on sand, waves as soundtrack. Different teachers each day offering various styles from gentle flow to dynamic Ashtanga. Free or donation-based — just show up at 7:30am. The most beautiful yoga setting on the island.		f	2026-04-12 09:29:18.754699	2026-04-12 09:29:18.754699
harmony-beach-club	Harmony Beach Club	club	9.69849967956543	100.02100372314453	Popular beach club in Baan Tai with a solid reputation (4.4 stars, 300+ reviews). Day-to-night concept with beach lounging, cocktails and evening DJ sets. The sound is house and melodic techno leaning. Regular events and themed parties. Friendly, mixed crowd of tourists and residents. One of the more polished beachfront venues outside Haad Rin.		f	2026-04-12 09:29:18.692532	2026-04-12 09:29:18.692532
the-sanctuary	The Sanctuary	yoga	9.682999610900879	100.07499694824219	Iconic wellness resort at Haad Tien accessible by boat or jungle trail. Daily yoga classes, detox programs, fasting retreats and a legendary vegetarian restaurant. One of the original healing centers in Southeast Asia, running since the 90s. The cliff-top yoga shala overlooking the sea is unforgettable.		f	2026-04-12 09:29:18.71307	2026-04-12 09:29:18.71307
same-same-yoga	Same Same Yoga	yoga	9.720999717712402	100	Popular community yoga space in Sri Thanu with affordable drop-in classes for all levels. Morning and evening sessions, plus ecstatic dance events. The social vibe is strong — many travelers make lifelong friends here. Check their board for the weekly schedule.		f	2026-04-12 09:29:18.750203	2026-04-12 09:29:18.750203
remote-digital-la-casa	Remote & Digital La Casa	coworking	9.710000038146973	100.02999877929688	Oceanfront coworking at La Casa Tropicana in Baan Tai. Air-conditioned with phone booths, printers and fast internet. Monthly rates around 3,000 THB — one of the best deals on the island. The oceanside setting makes lunch breaks feel like vacation. Also has a second location at Sunset Hill Resort.		f	2026-04-12 09:29:18.769114	2026-04-12 09:29:18.769114
420-club	420 Club	club	9.78499984741211	100.00499725341797	Breathtaking hilltop venue in the Mae Haad area with panoramic 360-degree views of the sea, Koh Ma island and Ang Thong Marine Park. One of the best sunset viewpoints on the island combined with a chill bar and dispensary. Perched on a hillside with incredible vistas in every direction. Open daily 10am-9pm. More of a sunset spot than a late-night club — but the views are unmatched.		f	2026-04-12 09:29:18.698038	2026-04-12 09:29:18.698038
beachub	Beachub	coworking	9.723999977111816	99.99199676513672	The oldest coworking space on Koh Phangan, right on Zen Beach with ocean views. Open-air desks plus AC room, organic restaurant and cocktail bar on the beach. The vibe blends productivity with tropical paradise — bring your laptop, end the day with a swim. Monthly passes available.		f	2026-04-12 09:29:18.759451	2026-04-12 09:29:18.759451
wonderland-healing	Wonderland Healing Center	yoga	9.720000267028809	100.01499938964844	Holistic healing center in Sri Thanu offering yoga, breathwork, sound healing and detox programs. Beautiful tropical garden setting with open-air shalas. Known for their fasting and cleansing retreats. The community vibe is warm and welcoming — great for solo travelers.		f	2026-04-12 09:29:18.717709	2026-04-12 09:29:18.717709
pyramid-yoga	Pyramid Yoga Center	yoga	9.718999862670898	100.01000213623047	Unique yoga center with a distinctive pyramid-shaped shala that enhances energy and focus. Teacher training courses, daily classes and wellness workshops. The architecture alone makes it worth a visit. Located in the Sri Thanu area near the beach.		f	2026-04-12 09:29:18.745623	2026-04-12 09:29:18.745623
orion-healing	Orion Healing Centre	yoga	9.722000122070312	99.99800109863281	Well-established healing center on the west coast offering yoga, detox, meditation and colonic treatments. The vegetarian buffet restaurant is one of the best on the island. Multi-day programs available with accommodation. Popular with long-stay visitors seeking deep transformation.		f	2026-04-12 09:29:18.722131	2026-04-12 09:29:18.722131
one-yoga	One Yoga Thailand	yoga	9.718000411987305	100.00499725341797	Professional yoga studio offering teacher training certifications (RYT-200, RYT-300) and daily classes. Located near Sri Thanu beach with a modern, airy shala. Great for serious practitioners looking to deepen their practice. Also offers workshops on alignment and philosophy.		f	2026-04-12 09:29:18.731617	2026-04-12 09:29:18.731617
merkaba-beach-club	Merkaba Beach Club	club	9.697500228881836	100.02400207519531	Purpose-built beach club on an idyllic private beach in Ban Tai among lush palm trees. Fully covered dance area with 24 speakers placed all around the venue and swimming pool. Psytrance, house and psychedelic events every Friday. Brilliant electro vibes, pool, good bar and awesome beach. Previously known as part of the Samsara complex — now its own brand.		f	2026-04-12 09:29:18.687849	2026-04-12 09:29:18.687849
hustle-club	Hustle Club	coworking	9.715999603271484	100.00599670410156	Slick modern coworking with pool and ocean views from the deck. Hot desks from 250 THB/day, private desks from 5,400 THB/month. AC throughout, fast fiber internet, meeting rooms and phone booths. Brings city-level professionalism to island life. Popular with entrepreneurs and startup founders.		f	2026-04-12 09:29:18.764416	2026-04-12 09:29:18.764416
ananda-yoga	Ananda Yoga & Detox	yoga	9.725000381469727	99.9749984741211	Beachfront yoga and detox center in Srithanu village. Daily drop-in classes from gentle hatha to power vinyasa. Their juice cleanse programs are highly rated. Small, personal and family-run — you will feel like part of the community within a day.		f	2026-04-12 09:29:18.727223	2026-04-12 09:29:18.727223
digital-nomads-phangan	Digital Nomads Phangan	coworking	9.711999893188477	100.0260009765625	Coliving and coworking space dedicated to the digital nomad lifestyle. Over 10 years on the island — they help with paperwork (TM30, visa extensions, legal contracts). Community-focused with events, networking and shared living spaces. The full package for remote workers planning an extended stay.		f	2026-04-12 09:29:18.802596	2026-04-12 09:29:18.802596
coworking-h24	Coworking Space H24	coworking	9.703499794006348	100.0199966430664	24-hour coworking space in Thong Sala for night owls and early birds alike. Flexible access hours mean you can work on any schedule. Air-conditioned, reliable internet, quiet environment. Affordable rates for both short-term visitors and long-stay digital nomads.		f	2026-04-12 09:29:18.798036	2026-04-12 09:29:18.798036
diamond-muay-thai	Diamond Muay Thai	sport	9.704999923706055	100.0199966430664	Authentic Thai boxing camp established in 2011, one of the best camps in South Thailand. Daily classes 8-10am and 4-6pm (except Sundays). First class 300 THB (25% discount), regular 400 THB. Train & Stay packages with on-site accommodation. Welcomes all levels from tourists to pro fighters.		f	2026-04-12 09:29:18.864074	2026-04-12 09:29:18.864074
dots-coffee	Dots Coffee	coworking	9.70300006866455	100.01699829101562	The love child of a gourmet coffee shop and a cool coworking place in the sun. Artisanal coffee, reliable WiFi and a work-friendly atmosphere in central Thong Sala. No membership needed — just order a drink and open your laptop. Popular morning spot for digital nomads who need a caffeine kick before deep work.		f	2026-04-12 09:29:18.78384	2026-04-12 09:29:18.78384
evolve-health-club	Evolve Health Club	sport	9.708999633789062	100.02400207519531	The island's most trusted training center blending Thai tradition with modern fitness. Muay Thai classes with 15-20min one-on-one pad work per session. Fully equipped gym, outdoor space, sauna, ice bath. Complimentary towels, water and on-site healthy food. Morning 90min and evening 120min sessions.		f	2026-04-12 09:29:18.869037	2026-04-12 09:29:18.869037
dive-inn-phangan	The Dive Inn	diving	9.760000228881836	100.00299835205078	One of the most firmly established and well-respected PADI 5-Star centres on Koh Phangan, operating since 2002. Just 30m from Chaloklum pier. Known for small groups split by experience level — beginners never slow down advanced divers. Staff speaks 9+ languages.		f	2026-04-12 09:29:18.821055	2026-04-12 09:29:18.821055
chaloklum-diving	Chaloklum Diving	diving	9.76099967956543	100.00399780273438	PADI 5-Star Dive Centre in Chaloklum with TripAdvisor awards. Specialized in small groups of max 4 people for personalized attention. Scuba diving, snorkeling and PADI instruction from beginner to advanced. The Chaloklum bay location gives easy access to the best dive sites on the north coast.		f	2026-04-12 09:29:18.811662	2026-04-12 09:29:18.811662
cospace-phangan	Cospace	coworking	9.704999923706055	100.0250015258789	Two locations on Koh Phangan with fast internet, printers, AC, pool and beach access. Day passes from 200 THB, monthly from 3,000 THB. Meeting rooms, community events and drinking water included. Good for freelancers who want flexibility — easy to switch between locations based on mood.		f	2026-04-12 09:29:18.773663	2026-04-12 09:29:18.773663
venom-muay-thai	Venom Muay Thai	sport	9.711000442504883	100.0260009765625	Unlimited Muay Thai sessions twice daily, six days a week. Monthly fight nights on the 28th that have become a cornerstone of Koh Phangan culture — attracting fans, fighters and newcomers. Central island location convenient for everyday services. Great for those wanting an immersive training camp experience.		f	2026-04-12 09:29:18.874473	2026-04-12 09:29:18.874473
sail-rock-divers	Sail Rock Divers	diving	9.758999824523926	100.00599670410156	PADI 5-Star resort in Chaloklum with their own bungalow accommodation and pool training facility. Courses from Open Water to PADI Instructor level. Their 16m dive boat takes you to the legendary Sail Rock — a 30m underwater pinnacle famous for whale shark sightings. Small groups guarantee quality instruction.		f	2026-04-12 09:29:18.807161	2026-04-12 09:29:18.807161
rittisak-muay-thai	Rittisak Muay Thai	sport	9.758000373840332	100.00499725341797	Located in peaceful Chaloklum fishing village, surrounded by mountains and turquoise water. Extremely welcoming environment for everyone — beginners to competitors. Also offers kids' classes, making it family-friendly. On-site accommodation for a fully immersive training experience. Many call it the best gym on the island.		f	2026-04-12 09:29:18.883459	2026-04-12 09:29:18.883459
remote-digital-district	Remote & Digital @The District	coworking	9.704000473022461	100.01899719238281	Second branch of Remote & Digital, located in the Koh Phangan Signature building in Thong Sala. Modern air-conditioned space with all the essentials — fast WiFi, printing, phone booths. Convenient central location near the pier, restaurants and shops. Great for those who prefer a town environment.		f	2026-04-12 09:29:18.793437	2026-04-12 09:29:18.793437
phangan-zipline	Phangan Zipline (Wang Sai)	sport	9.73799991607666	99.9749984741211	Adventure park at Wang Sai Waterfall with 30m via ferrata climb, sky bridge walk, sky bike ride and a 150m zipline across a valley with waterfall views. Different packages for various thrill levels. Combine with a dip in the waterfall pool after your adrenaline rush. Fun for groups and families.		f	2026-04-12 09:29:18.888261	2026-04-12 09:29:18.888261
phangan-muay-thai	Phangan Muay Thai & Fitness	sport	9.706999778747559	100.02200317382812	The first Muay Thai gym on Koh Phangan, running for 15+ years. Low student-to-trainer ratio for proper attention. Fully equipped fitness gym on premises plus a Muay Thai shop with supplements. Trains both Thais and foreigners of all levels — from first-timers to fighters preparing for bouts.		f	2026-04-12 09:29:18.859581	2026-04-12 09:29:18.859581
make-space-chaloklum	Make Space	coworking	9.760000228881836	100.00499725341797	Coworking space at Utopia Resort in Chaloklum, the quiet fishing village in the north. Fast WiFi, comfortable desks, and a peaceful atmosphere away from the tourist areas. Great for focused deep work sessions. The nearby beach and restaurants make it easy to stay productive all day.		f	2026-04-12 09:29:18.788487	2026-04-12 09:29:18.788487
m19-muay-thai	M19 Muay Thai	sport	9.729999542236328	100.01000213623047	"Zero to Hero" program turning practitioners of any level into boxers. Situated between jungle and mountain with state-of-the-art facilities — complete training room, sparring area, clinching zone, bag and pad work stations, and ice baths for recovery. One of the most unique training experiences on the island.		f	2026-04-12 09:29:18.879027	2026-04-12 09:29:18.879027
lotus-diving	Lotus Diving	diving	9.758000373840332	100.00800323486328	SSI Teacher Training Centre in Chaloklum with a strong focus on marine conservation. Environmental programs, underwater cleanups and biodiversity education alongside dive training. If you want to learn diving while giving back to the ocean, this is your school. Great eco-conscious community.		f	2026-04-12 09:29:18.816368	2026-04-12 09:29:18.816368
inner-space-coworking	Inner Space Coworking	coworking	9.72599983215332	99.99700164794922	Hybrid workspace in Srithanu where mindfulness meets the MacBook — yoga sessions during your break. Hot desk 350 THB/day, unlimited tea and coffee, 24/7 access. The concept blends work productivity with spiritual alignment. Also hosts workshops on digital entrepreneurship and creative skills.		f	2026-04-12 09:29:18.778406	2026-04-12 09:29:18.778406
pantip-market-thongsala	Pantip Market	market	9.704000473022461	100.01799774169922	Daily food market in central Thong Sala running noon to 11pm. Indoor vendor stalls plus outdoor carts. Full Thai meals for 40-80 THB — unbeatable prices on the island. Pad thai, green curry, fresh spring rolls, grilled meats, fresh seafood and custom omelettes. A favorite of locals and budget travelers alike.		t	2026-04-12 09:29:18.906284	2026-04-12 09:29:18.906284
dreamland-divers	Dreamland Divers	diving	9.748000144958496	100.08200073242188	Headquartered at Dreamland Resort at Thong Nai Pan Yai with a custom-designed premium dive pool. SSI & PADI specialists offering full instructor training. Retail and booking shop in Thong Nai Pan Noi. The east coast location gives unique access to less-visited dive sites.		t	2026-04-12 09:29:18.835844	2026-04-12 09:29:18.835844
tuk-massage-haad-salad	Tuk Massage (Haad Salad)	spa	9.744999885559082	99.97000122070312	Beach-based massage right on beautiful Haad Salad. Thai massage, head and shoulder, body and foot scrubs, aloe vera treatments — all with the sound of waves. Nothing beats a massage on the beach. Affordable prices, skilled therapists. Combine with a swim before or after for the ultimate relaxation day.		f	2026-04-12 09:29:18.972105	2026-04-12 09:29:18.972105
siam-healing-center	Siam Healing Center	spa	9.70300006866455	100.01699829101562	Traditional Thai massage, sports massage, yoga classes and on-site cafe in central Thong Sala. A holistic wellness hub combining body work with movement and good food. Experienced Thai therapists who understand both traditional techniques and modern sports recovery. Walk-in friendly, very central location.		f	2026-04-12 09:29:18.976822	2026-04-12 09:29:18.976822
jungle-gym-phangan	Jungle Gym Phangan	sport	9.706000328063965	100.02100372314453	Outdoor fitness gym set in the jungle near Thong Sala. Free weights, functional training equipment and TRX in a natural open-air setting. The jungle canopy keeps you shaded and the breeze keeps you cool. Day passes available. Popular with long-stay travelers who want to stay fit without a fancy gym.		f	2026-04-12 09:29:18.897443	2026-04-12 09:29:18.897443
triangle-ink-sak-yant	Triangle Ink (Sak Yant)	tattoo	9.722000122070312	99.99700164794922	The only place on Koh Phangan for a true, authentic Sak Yant tattoo. Ajahn Man is a real practitioner — years of study in the sacred geometric tradition, not a commercial tattoo shop copying designs. His hobbit-style studio in Sri Thanu is an experience in itself. If you want a spiritually meaningful Sak Yant, this is the only option.		f	2026-04-12 09:29:18.986124	2026-04-12 09:29:18.986124
the-dome-sauna	The Dome Herbal Steam Sauna	spa	9.71500015258789	100.01000213623047	Much more than a steam sauna — a one-of-a-kind mystical venue surrounded by nature, built by a 70-year-old American named Dave. Two acoustic domes designed for healing vibrations. Herbal steam, vegan snacks, drinks. Truly the ultimate atmosphere for relaxation and healing. A Koh Phangan legend.		f	2026-04-12 09:29:18.95809	2026-04-12 09:29:18.95809
chaloklum-sunday-market	Chaloklum Sunday Market	market	9.760000228881836	100.00499725341797	Every Sunday 5-9pm at Chaloklum fishing village waterfront. Like Saturday's market but with ocean views, live Thai music at sunset and fewer crowds. The laid-back northern village atmosphere makes it special. Great food, local crafts, and a genuinely relaxed evening out. 20min ride from Thong Sala.		f	2026-04-12 09:29:18.910911	2026-04-12 09:29:18.910911
reefers-dive-resort	Reefer's Dive Resort	diving	9.734999656677246	99.98200225830078	Dive center at Sandy Bay Resort beachfront in Haad Yao. Dive and snorkel trips to nearby reefs plus Explore Scuba courses for beginners starting from age 8. Family-friendly atmosphere with direct beach access. Great for combining a beach holiday with diving — no need to travel far for your morning dive.		f	2026-04-12 09:29:18.845561	2026-04-12 09:29:18.845561
sri-thanu-market	Sri Thanu Market	market	9.723999977111816	99.99299621582031	Located in the heart of Koh Phangan's yoga district. Smaller than Thong Sala markets but distinguished by organic produce, vegan/vegetarian food options and eco-friendly products. Perfect for health-conscious shoppers. Handmade cosmetics, essential oils, raw treats and sustainable fashion. Very Srithanu vibes.		f	2026-04-12 09:29:18.915386	2026-04-12 09:29:18.915386
cocohut-spa	Cocohut Beach Resort Spa	spa	9.687000274658203	100.05999755859375	Spa at the gorgeous Cocohut resort in the Leela Beach area. Thai massage, dual-therapist four-hand treatments and luxury packages with outdoor showers. The beachfront setting overlooking Leela Beach makes every treatment feel extra special. Book the couples package for a truly romantic experience.		f	2026-04-12 09:29:18.98145	2026-04-12 09:29:18.98145
saturday-walking-street-market	Saturday Walking Street	market	9.70300006866455	100.01699829101562	Koh Phangan's biggest and most famous market on Thong Sala's old Chinese street, every Saturday 4-10pm. Hundreds of stalls with food, clothing, art and souvenirs. Enter from pier side for food stalls, further down for crafts and art. Arrive 5-6pm before the 7-9pm crush. Truly unique handmade items at great prices.		f	2026-04-12 09:29:18.901872	2026-04-12 09:29:18.901872
tanaporn-massage	Tanaporn Massage House	spa	9.708999633789062	100.02999877929688	Authentic Thai treatments in a beautiful traditional Thai house with garden in Ban Tai. Professional massage, spa treatments and facials in a picturesque setting. The traditional architecture adds to the experience — it feels like stepping back in time. Very popular with long-term expats who know the good spots.		f	2026-04-12 09:29:18.967591	2026-04-12 09:29:18.967591
pure-relax-spa	Pure Relax Spa	spa	9.706000328063965	100.0250015258789	Perfect for massage newcomers — calm, exclusive environment designed to meet guests where they are at. No intimidation, just pure relaxation. Professional therapists skilled in multiple styles. One of the most popular spas on the island with consistently excellent reviews. Walk-ins welcome.		f	2026-04-12 09:29:18.953347	2026-04-12 09:29:18.953347
plongee-diving	Plongee Koh Phangan	diving	9.710000038146973	100.03500366210938	Comprehensive dive center with the deepest training pool on the island (5 meters). IANTD and SSI facility offering technical diving including rebreather, cave and wreck courses. On-site accommodation and restaurant. French-language instruction available. Strong focus on safety and personalized service.		f	2026-04-12 09:29:18.840905	2026-04-12 09:29:18.840905
phangan-divers	Phangan Divers	diving	9.734000205993652	99.98100280761719	Established dive center near Haad Yao beach offering PADI courses from beginner to divemaster. Known for relaxed, patient instructors who take time with nervous first-timers. Daily fun dives and snorkeling trips. Great reef visibility from the Haad Yao coast — often spot turtles, reef sharks and rays.		f	2026-04-12 09:29:18.850136	2026-04-12 09:29:18.850136
maa-phangan	MAA Koh Phangan	sport	9.71399974822998	100.02799987792969	Martial Arts Academy offering Muay Thai, Kickboxing, Boxing, fitness, yoga and ice baths. Considered by many the best and most professional fighting gym on the island — and in the Top 10 for all of Thailand. Experienced passionate instructors dedicated to all levels. Serious training in a supportive environment.		f	2026-04-12 09:29:18.854649	2026-04-12 09:29:18.854649
kanda-massage	Kanda Massage	spa	9.704000473022461	100.01799774169922	Near Pantip Night Market in Thong Sala — consistently high standard of service at very reasonable prices. Thai massage, foot reflexology, coconut oil massage, Swedish, aloe vera. Friendly, polite and professional staff. Regulars come back daily — one reviewer visited 10 times in a single holiday and was happy every time.		f	2026-04-12 09:29:18.962998	2026-04-12 09:29:18.962998
woody-weed-shop	Woody Weed Shop	market	9.709095001220703	99.9925765991211	The legendary Woody Weed Shop in Thong Sala — your starting point for the Pirate Quest! Premium strains, friendly vibes, and the best cannabis selection on Koh Phangan. Pick up your quest map and begin the adventure here.		t	2026-04-12 09:29:18.159551	2026-04-12 09:29:18.159551
cm-vocational-cooking	C&M Vocational School Cooking	restaurant	9.70300006866455	100.01899719238281	Cooking classes on Tuesdays, Thursdays and Saturdays at a proper vocational school. Learn to prepare dishes from scratch — emphasis on Thai food being healthy with unique herb and spice combinations. More structured and educational than casual classes. Experience the secrets of Thai cooking technique.		f	2026-04-12 09:29:19.072043	2026-04-12 09:29:19.072043
tiki-tattoo-studio	Tiki Tattoo Studio	tattoo	9.704999923706055	100.02100372314453	Over 18 years of excellence — founded by Tikiroa, born in New Zealand with Maori and Dutch heritage, blending warrior spirit of Maori tradition with Thai bamboo technique. Experts in Sak Yant sacred geometry, traditional Thai art, Maori tribal, and contemporary designs. One of the most renowned studios in Southeast Asia.		f	2026-04-12 09:29:18.990936	2026-04-12 09:29:18.990936
custom-tattoo-tnp	Custom Tattoo TNP	tattoo	9.74899959564209	100.08100128173828	Specialist studio in Thong Nai Pan Noi for Sak Yant, Traditional Asian Art, Japanese style, realistic, watercolor, fine line and minimal tattoos. Glowing reviews for hygiene and professionalism. The east coast location makes it convenient if you are staying in the Thong Nai Pan area.		f	2026-04-12 09:29:19.000645	2026-04-12 09:29:19.000645
seaside-sunset-bar	Seaside Sunset Bar	bar	9.67199993133545	100.06300354003906	Seaside nightclub and bar at Haad Rin West with a relaxed atmosphere. Beanbags, coloured lights and an intimate dancefloor. Mix of techno, house, disco and minimal. Hosts Solar Conexion events with premium audio-visual journeys, sunset spot, art market and fire shows. A more chilled alternative to the Haad Rin party madness.		f	2026-04-12 09:29:18.454724	2026-04-12 09:29:18.454724
haad-rin-walking-street	Haad Rin Walking Street	market	9.673999786376953	100.06800079345703	The main strip in Haad Rin village lined with shops, restaurants and bars. Most lively around Full Moon Party time but active year-round. Tattoo shops, beachwear, souvenirs and street food. The southern tip of the island's commercial heart — more party-oriented than other markets.		f	2026-04-12 09:29:18.925071	2026-04-12 09:29:18.925071
bamboo-rooms-phangan	The Bamboo Rooms	tattoo	9.706000328063965	100.02300262451172	Owned by world-record-breaking, multi-award-winning Ajarn Keng — a Thai-UK bamboo tattoo master. Bamboo tattoos are delicately tapped into skin by hand using super-fine needles, resulting in less pain, less bleeding and healing in about 2 days vs weeks for machine tattoos. Studios also in Samui and UK.		f	2026-04-12 09:29:18.995439	2026-04-12 09:29:18.995439
sak-ink-phangan	Sak Ink	tattoo	9.706999778747559	100.02899932861328	Located on Sunsets Road in Ban Tai. Specializes in both bamboo and machine tattoos, with particular skill in cover-ups — turning old tattoos into new, beautiful designs. 240+ five-star reviews. Great if you have an old tattoo you want refreshed or hidden. Creative artists who love a challenge.		f	2026-04-12 09:29:19.015231	2026-04-12 09:29:19.015231
siris-island-cafe	Siri's Island Cafe	restaurant	9.704999923706055	100.01499938964844	Top-rated restaurant on the island with 4.8 stars. Famous for the best khao soi many visitors have ever tasted. Mix of European and Asian cuisine with generous portions. The owner Siri is a character — warm, welcoming and passionate about food. Reservations recommended for dinner as it fills up fast.		f	2026-04-12 09:29:18.361119	2026-04-12 09:29:18.361119
ayurvana-spa	Ayurvana Spa (Santhiya Resort)	spa	9.751999855041504	100.0770034790039	Rated #1 spa on Koh Phangan at the luxurious Santhiya Resort. Ancient Thai ingredients blended with modern skincare — milk baths, body scrubs, signature massages and facials. Therapists are professional and attentive to every detail. The cliff-top setting adds to the sense of total escape. Reservations recommended.		f	2026-04-12 09:29:18.939085	2026-04-12 09:29:18.939085
than-sadet-national-park	Than Sadet National Park	nature	9.739999771118164	100.04499816894531	National park covering one-third of Koh Phangan with pristine jungle, waterfalls, hiking trails and remote beaches. The nature loop trail from headquarters takes about an hour through tall trees, gnarled vines, ferns and orchids. Entry 100 THB. Combine with visits to Than Sadet Waterfall and Phaeng Waterfall. The best way to experience the wild heart of the island.		f	2026-04-12 09:29:18.548086	2026-04-12 09:29:18.548086
bizarre-bazaar-phangan	Bizarre Bazaar	market	9.725000381469727	99.99600219726562	Eclectic market in the Srithanu area with a mix of handmade jewelry, crystals, clothing and artwork by local artisans and traveling makers. More boutique and curated than the big night markets. Great place to find truly unique gifts and one-of-a-kind pieces. Often features live music and chai stalls.		f	2026-04-12 09:29:18.929779	2026-04-12 09:29:18.929779
rockstar-tattoo	RockStar Tattoo	tattoo	9.708999633789062	100.02999877929688	Five-star rated studio in Ban Tai with 470+ reviews. Custom designs, both bamboo and machine techniques. The artists are known for translating your ideas into stunning artwork. Professional, clean and welcoming atmosphere. Great for first-timers who are nervous — the team makes you feel comfortable.		f	2026-04-12 09:29:19.01035	2026-04-12 09:29:19.01035
pink-panther-cooking	Pink Panther Cooking Class	restaurant	9.704000473022461	100.0199966430664	Home-style Thai cooking with market tour. Instructors Atilla and Fai are warm and welcoming — small group, personal experience. Learn Papaya Salad, Massaman Curry, Pad Thai and Tom Yum Kung. The home setting makes it feel like cooking with Thai friends rather than attending a class.		f	2026-04-12 09:29:19.067213	2026-04-12 09:29:19.067213
muais-cooking-academy	Muai's Traditional Cooking Academy	restaurant	9.706000328063965	100.02400207519531	Not just a cooking lesson but a full cultural experience — 20 years of cooking experience teaching family recipes. Market tour included. Combines fun, learning and fantastic food. One of the most authentic Thai cooking experiences on the island. Small class sizes keep it personal and hands-on.		f	2026-04-12 09:29:19.062438	2026-04-12 09:29:19.062438
lavella-spa	Lavella Spa	spa	9.708000183105469	100.03199768066406	Extensive selection of massage therapies plus sauna, bath and jacuzzi experiences in Ban Tai. Techniques from traditional Thai to deep tissue and aromatherapy. Mountain View Package includes 60min sauna, milky bath, body scrub and hot aromatherapy massage. Open 10:00-22:00 daily. Great value for a premium experience.		f	2026-04-12 09:29:18.948363	2026-04-12 09:29:18.948363
koh-ma-snorkeling	Koh Ma Island & Reef	nature	9.78600025177002	99.95700073242188	Tiny uninhabited island connected to Mae Haad Beach by a sandbar at low tide. The surrounding coral reef is the best snorkeling spot on Koh Phangan — breeding ground for parrotfish, clownfish and sea turtles. Walk across at low tide or swim at high tide. Bring your own mask and fins. The underwater world here rivals Koh Tao.		f	2026-04-12 09:29:18.543255	2026-04-12 09:29:18.543255
ink-point-tattoo	Ink Point Tattoo	tattoo	9.708000183105469	100.03099822998047	Popular tattoo shop in Ban Tai (next to Mama Mia Pizzeria) with 750+ five-star reviews. Talented team creating custom designs in multiple styles — traditional bamboo and modern machine. High hygiene standards, English-speaking artists. Drop in for a consultation or book ahead for complex pieces.		f	2026-04-12 09:29:19.005496	2026-04-12 09:29:19.005496
haad-rin-beach	Haad Rin Beach	beach	9.67490005493164	100.06559753417969	The world-famous Full Moon Party beach. By day it is a regular tropical beach with bars and restaurants. By night during full moon it transforms into the biggest beach party on the planet with up to 30,000 ravers. Visit the sunrise side for the party, sunset side for the view.	https://upload.wikimedia.org/wikipedia/commons/thumb/0/0d/Koh_Phangan%2C_Haad_Rin_Sunrise_Beach_%286218403786%29.jpg/960px-Koh_Phangan%2C_Haad_Rin_Sunrise_Beach_%286218403786%29.jpg	t	2026-04-12 09:29:18.216643	2026-04-12 09:29:18.216643
h2o-original	H2O Original Thailand	diving	9.75	100.08000183105469	PADI 5-Star Centre and the only recommended dive company for four and five-star resorts (Anantara, Buri Rasa, Panviman, Santhiya). Professional speedboat service departing from Thong Nai Pan at later hours to avoid crowds. Premium experience — trips to Sail Rock, Ang Thong, Koh Ma and Koh Tao wreck dives.		f	2026-04-12 09:29:18.830977	2026-04-12 09:29:18.830977
phangan-thai-cooking	The Phangan Thai Cooking Class	restaurant	9.708000183105469	100.0260009765625	Chef Oy — a professional Thai chef with international experience (Thailand, Belgium, Australia). 3-dish option 1,200 THB, 4-dish with dessert 1,500 THB. Green curry, Massaman, Pad Thai, cashew chicken. The full experience takes 4 hours including market trip. Great value culinary education.		f	2026-04-12 09:29:19.053166	2026-04-12 09:29:19.053166
southern-ink-tattoo	Southern Ink Tattoo	tattoo	9.675000190734863	100.06700134277344	Bamboo-only studio in Haad Rin. They have honed their craft exclusively in bamboo technique to ensure amazing creations — as good as machine work but without the pain. If you specifically want a bamboo tattoo, these specialists have dedicated their entire practice to perfecting this one art form.		f	2026-04-12 09:29:19.02485	2026-04-12 09:29:19.02485
sak-yant-seethanu	Sak Yant Tattoo Studio	tattoo	9.722999572753906	99.99500274658203	Tattoo studio in Seethanu offering both bamboo and machine tattoos with a focus on Sak Yant sacred designs. Drop in for a free consultation or book via their website. The Seethanu location puts you in the heart of the spiritual/yoga district — fitting for a sacred tattoo experience.		f	2026-04-12 09:29:19.029638	2026-04-12 09:29:19.029638
proud-home-cooking	Proud Home Cooking Class	restaurant	9.711999893188477	100.02999877929688	Instructor Kik is an excellent teacher — food comes out absolutely delicious, some of the best Thai food visitors have ever eaten. Coeliac-friendly with gluten-free sauces provided. Chatty, funny and informative. Perfect for dietary-restricted travelers who want to learn Thai cooking adapted to their needs.		f	2026-04-12 09:29:19.057629	2026-04-12 09:29:19.057629
three-sixty-bar	Three Sixty Bar	viewpoint	9.791999816894531	99.97000122070312	Hilltop bar near Malibu Beach with panoramic views in every direction. Come for cocktails at sunset — the light show over the ocean is unforgettable. Live chill-out music, comfortable cushion seating and a relaxed vibe. Book a table in advance for full moon nights.		f	2026-04-12 09:29:18.284279	2026-04-12 09:29:18.284279
thongsala-night-market	Thong Sala Night Market	market	9.703499794006348	100.01750183105469	Nightly food market near the pier in Thong Sala. Cheaper and more local than Saturday Walking Street — this is where residents eat. Open every evening with rotating vendors. Grilled seafood, som tam, mango sticky rice and fresh fruit shakes. No tourist markup, just honest Thai street food at local prices.		f	2026-04-12 09:29:18.920356	2026-04-12 09:29:18.920356
5f46f7fd-3873-4e66-aec9-ebcfd2300ca0	E2E R2	beach	9.699999809265137	100	x		f	2026-05-22 08:59:39.213262	2026-05-22 08:59:39.213262
plantasia-cinema	Plantasia Outdoor Cinema	cinema	9.710000038146973	100.02799987792969	Extremely atmospheric outdoor cinema with a pond and fountain setting. Daily screenings at 20:30 (except Tuesdays). Good food, drinks and a magical garden atmosphere. Less known than Moonlight but equally charming — the water features and tropical plants create an almost dreamlike viewing experience.		f	2026-04-12 09:29:19.038999	2026-04-12 09:29:19.038999
big-magic-tattoo	Big Magic Tattoo	tattoo	9.710000038146973	100.0250015258789	Mr Big has 18 years of tattooing experience and specializes in bamboo tattoos originating from Thai tradition. The bamboo technique creates results as detailed as machine work but with the unique handmade character that can only come from manual artistry. A true craftsman of the traditional method.		f	2026-04-12 09:29:19.020026	2026-04-12 09:29:19.020026
shakti-yoga	Shakti Yoga Retreat	yoga	9.729999542236328	99.97000122070312	Intimate yoga retreat center on the quiet northwest coast. Small group classes with experienced teachers from around the world. Focus on traditional Ashtanga and Hatha styles. The peaceful jungle setting is perfect for deep practice and meditation. Multi-day retreat packages available.		f	2026-04-12 09:29:18.736168	2026-04-12 09:29:18.736168
my-wok-and-me	My Wok and Me (Cooking Class)	restaurant	9.704999923706055	100.02300262451172	Highlight of any Koh Phangan trip — bicycle ride to the local market, live tour of ingredients, then hands-on prep of 4 Thai dishes. Chef Oi and staff are incredibly efficient teachers. Small groups so you meet everyone. Ends with a communal feast of everything you cooked. Book early, fills up fast.		f	2026-04-12 09:29:19.048595	2026-04-12 09:29:19.048595
moonlight-cinema	Moonlight Cinema	cinema	9.70300006866455	100.01750183105469	Enchanted movie garden in the heart of Thong Sala — one of the most unique theatre seating arrangements in Asia. Comfy pillows under the stars, new and classic films. Wholesome menu with loads of vegan options, sensational smoothie and juice bar. The perfect chill evening alternative to parties. Near the night market.		f	2026-04-12 09:29:19.034351	2026-04-12 09:29:19.034351
lungmee-cinema	Lungmee Cinema	cinema	9.704999923706055	100.02200317382812	The largest high-definition screen on all of Koh Phangan. Created as a relaxing respite from parties — rejuvenate with delicious nutritious food, tranquil garden setting and cinematic treats. Excellent feedback since day one. Perfect for those nights when you want entertainment without the bass drops.		f	2026-04-12 09:29:19.043751	2026-04-12 09:29:19.043751
ang-thong-marine-park	Ang Thong Marine Park	nature	9.630000114440918	99.69999694824219	Stunning archipelago of 42 limestone islands in the Gulf of Thailand. Crystal-clear waters, hidden lagoons, white sand beaches and dramatic cliff formations. Day trips include kayaking, hiking to viewpoints, swimming and snorkeling. The Emerald Lake (Talay Nai) inside one of the islands is surreal. Book day trips from Thong Sala pier — runs daily in high season.		f	2026-04-12 09:29:18.562986	2026-04-12 09:29:18.562986
anahata-yoga	Anahata Yoga Shala	yoga	9.72700023651123	99.99600219726562	Open-air bamboo yoga shala surrounded by coconut palms near Haad Chao Phao. Drop-in classes daily — vinyasa, yin, and meditation. The teachers rotate seasonally, bringing diverse styles. Affordable and authentic — no frills, just good yoga with ocean breeze.		f	2026-04-12 09:29:18.740762	2026-04-12 09:29:18.740762
basilico	Basilico	restaurant	9.710000038146973	99.99500274658203	Authentic Italian pizzeria with a wood-fired oven and homemade pasta in Thong Sala. Rated 4.7 stars with rave reviews for their thin-crust pizzas and fresh burrata. The Italian owner imports ingredients from Italy. Cozy garden setting with fairy lights. One of the best pizza spots in the Gulf islands.		f	2026-04-12 09:29:18.365818	2026-04-12 09:29:18.365818
asia-blue-scuba	Asia Blue Scuba	diving	9.70300006866455	100.01699829101562	The largest dive operator on Koh Phangan — PADI 5-Star Resort with 4 dive centers across the island (Thong Sala, Haad Yao, Haad Salad, Thong Nai Pan). Daily trips to Sail Rock, Koh Tao and Ang Thong Marine Park. PADI Scuba, Freediving, Snorkeling and First Aid courses. The go-to choice for convenience.		f	2026-04-12 09:29:18.826015	2026-04-12 09:29:18.826015
chill-up-club	Chill Up Club	club	9.697500228881836	100.03199768066406	Legendary mini-club on Ban Tai main road running since 2015. Home of "Phangan Calling" — weekly melodic techno, indie dance and tech house every Thursday from 8pm. Free entry. Intimate dancefloor, crisp sound system and carefully curated music. A favourite among long-term residents and expats. Also hosts guest DJs from Berlin and Ibiza regularly.		f	2026-04-12 09:29:18.645495	2026-04-12 09:29:18.645495
back-forth-wake-park	Back & Forth Wake Park	sport	9.739999771118164	99.9800033569336	Cable wakeboarding park with a friendly atmosphere perfect for beginners. Professional cable system pulls you along a course with obstacles and ramps. Lessons available for complete novices — you will be standing up within minutes. Chill vibe, cold drinks and great photos. Fun alternative to a beach day.		f	2026-04-12 09:29:18.892827	2026-04-12 09:29:18.892827
wat-phu-khao-noi	Wat Phu Khao Noi	temple	9.715700149536133	100.00440216064453	The oldest and most important temple on Koh Phangan. Golden pagoda sits on a hill behind Thong Sala with views over the town and sea. The interior murals tell stories from Buddhist scripture. Free entry — dress respectfully with covered shoulders and knees.	https://upload.wikimedia.org/wikipedia/commons/thumb/e/ef/Koh_Phangan%2C_Thailand-WatPhuKhaoNai_%282%29.JPG/960px-Koh_Phangan%2C_Thailand-WatPhuKhaoNai_%282%29.JPG	f	2026-04-12 09:29:18.468401	2026-04-12 09:29:18.468401
wat-pho-phangan	Wat Pho	temple	9.694000244140625	100.02300262451172	Famous for its traditional herbal steam sauna open to the public. The sauna runs daily and costs only 50 baht. Also offers authentic Thai massage by trained monks. A unique wellness experience you will not find at tourist spas.	https://upload.wikimedia.org/wikipedia/commons/thumb/5/51/Koh_Phangan%2C_Thailand-WatPhoHerbalSauna_%282%29.JPG/960px-Koh_Phangan%2C_Thailand-WatPhoHerbalSauna_%282%29.JPG	f	2026-04-12 09:29:18.48675	2026-04-12 09:29:18.48675
backyard-bar	Backyard Bar	club	9.675999641418457	100.06500244140625	Legendary Haad Rin pre-party warm-up spot. DJs play from 10pm, the crowd builds up before heading to the beach for Full Moon. Fire shows and cheap buckets. Even on non-party nights it is one of the liveliest bars in Haad Rin.		f	2026-04-12 09:29:18.616799	2026-04-12 09:29:18.616799
amsterdam-viewpoint	Amsterdam Bar Viewpoint	viewpoint	9.748499870300293	99.96399688720703	Two-storey clifftop bar with a stunning 180-degree ocean view facing west. The best sunset viewpoint on the island combined with cheap drinks and reggae vibes. Arrive by 4:30pm to get a good spot — both levels fill up fast. The view of the sun dropping into the Gulf of Thailand is unforgettable. No entrance fee — just buy a drink.		f	2026-04-12 09:29:18.308115	2026-04-12 09:29:18.308115
anantara-spa	Anantara Spa (Rasananda)	spa	9.75	100.08100128173828	Premium spa at Anantara Rasananda Villas on Thong Nai Pan Noi. Ayurvedic wellness programs crafted with leading doctors — vitality boosts, rejuvenation, complete transformation packages. Breezy teak suites nestled in limestone landscape with calming sea views. The most luxurious spa experience on the island.		f	2026-04-12 09:29:18.943925	2026-04-12 09:29:18.943925
amsterdam-bar	Amsterdam Bar	bar	9.748499870300293	99.96379852294922	Reggae vibes, pool table and a chill sunset atmosphere on the west coast. Popular with long-term residents and backpackers. Cheap drinks and friendly crowd. The perfect spot to wind down and watch the sun disappear.		f	2026-04-12 09:29:18.411854	2026-04-12 09:29:18.411854
\.


--
-- Data for Name: quests; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.quests (id, title, title_en, description, description_en, duration_minutes, difficulty, price_baht, image_url, photos, conditions, conditions_en, meeting_point, max_seats, is_active, created_at, updated_at) FROM stdin;
gta-quest-beaches	Маршрут «Три секретных пляжа»	Three Secret Beaches Route	Лодочный квест: три безлюдных пляжа за один день, на каждом — координаты следующего зашифрованы. Снорклинг, пикник и лёгкий трейл между точками.	Boat quest: three hidden beaches in one day, each hides the coded coordinates of the next. Snorkeling, picnic and a short trail between the stops.	240	лёгкая	1500.00	https://media-good-time-agency-130-17-9-230.sslip.io/woody-media/uploads/quest-beaches.jpg	[]	Уметь плавать. Солнцезащитный крем 50+. Маски и вода включены.	Able to swim. SPF 50+ recommended. Masks and water included.	Пирс Банг Тао	10	t	2026-11-26 14:31:48.237414+00	2026-11-26 14:31:48.237414+00
gta-quest-treasure	Кладоискатели: тайны старой виллы	Treasure Hunters: Old Villa Mystery	Квест с картой старой виллы: команды по 2–4 человека ищут подсказки, решают задачи и открывают код финального сундука. Приз сундука делится между командой.	Map-based quest on an old villa grounds: teams of 2-4 follow clues, solve tasks and crack the code of the final chest. The chest prize is shared by the team.	90	лёгкая	800.00	https://media-good-time-agency-130-17-9-230.sslip.io/woody-media/uploads/quest-villa.jpg	[]	Команды 2–4 человека. Удобная обувь. Фонарик не нужен.	Teams of 2-4. Comfortable shoes. No flashlight needed.	Ворота виллы Катху	12	t	2026-11-26 14:31:48.237414+00	2026-11-26 14:31:48.237414+00
gta-quest-quad	Квадро-квест: 5 чекпоинтов	Quad Quest: 5 Checkpoints	Маршрут на квадроциклах с пятью чекпоинтами: маяк Панва, банановая плантация, смотровая площадка Кхао Кхад, водопад и финал на закатном пляже. На каждом чекпоинте — задача и отметка в маршрутном листе.	Quad-bike route with five checkpoints: Panwa lighthouse, banana plantation, Khao Khad viewpoint, waterfall and a sunset-beach finish. Each checkpoint has a task and a stamp in your route sheet.	120	средняя	1200.00	https://media-good-time-agency-130-17-9-230.sslip.io/woody-media/uploads/quest-quad-cover.svg	[]	Возраст 16+. Права категории A. Закрытая обувь обязательна. Шлем и перчатки включены.	16+. Category A licence. Closed shoes required. Helmet and gloves included.	Прокат «Чалонг Квадро», Пхукет	8	t	2026-11-26 14:31:48.237414+00	2026-11-26 14:31:48.237414+00
\.


--
-- Data for Name: referral_events; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.referral_events (id, referrer_id, referred_id, code, bonus_paid, status, source, created_at, confirmed_at) FROM stdin;
d55a8f24-c7c6-4077-93bc-6327d7bf73d4	8420420131	7738578804	0u3KYyAT	0	pending	telegram_start	2026-06-16 05:58:01.717509+00	\N
42bff557-c8c8-468b-ae2a-a0ddd01c80dd	8420420131	409972991	0u3KYyAT	0	pending	telegram_start	2026-06-18 14:56:23.246272+00	\N
dd90680b-d2f1-459b-8491-335209b2814a	8420420131	186899413	0u3KYyAT	0	pending	telegram_start	2026-06-24 05:25:00.10048+00	\N
7f30d586-28a6-4056-896d-516bcfad548a	8420420131	250330133	0u3KYyAT	0	pending	telegram_start	2026-07-09 17:33:31.578115+00	\N
0a1c7b2f-f07d-4aee-95b8-aec7e2eecaad	671473327	6445915421	7KWDJFVH	0	pending	telegram_start	2026-08-05 16:26:43.420987+00	\N
37d48eca-bbfe-42f8-9be7-2c237e21a1fd	671473327	97464400	7KWDJFVH	0	pending	telegram_start	2026-08-05 16:41:14.743021+00	\N
fb7a47fe-ba07-4c09-b937-3d6783031df9	671473327	639315691	7KWDJFVH	0	pending	telegram_start	2026-08-05 17:01:42.218316+00	\N
cafdea1d-07cf-4304-a1eb-bbc36f44b561	671473327	136814395	7KWDJFVH	0	pending	telegram_start	2026-08-06 06:01:36.389216+00	\N
1f42236a-83c2-4f89-903d-07753f08e683	8420420131	5626590939	0u3KYyAT	0	pending	telegram_start	2026-08-06 11:15:54.39024+00	\N
c2f79b57-095f-48b6-afe9-809633310f9f	144022504	229866794	G5ZNKUBR	0	pending	telegram_start	2026-08-12 09:37:47.648079+00	\N
391c15d1-1818-422b-81db-6faa9ff65512	8420420131	944399124	0u3KYyAT	0	pending	telegram_start	2026-08-14 04:26:52.307194+00	\N
a40938a6-0119-421b-9b14-0f15cbc78a24	8420420131	8157886555	0u3KYyAT	0	pending	telegram_start	2026-08-15 13:14:25.042644+00	\N
d2c3df48-3e80-4e61-9137-0b96b1f75779	8420420131	88675577	0u3KYyAT	0	pending	telegram_start	2026-08-18 13:55:24.783185+00	\N
1acc5c18-c294-40ed-b13e-49a11961424f	144022504	134224325	G5ZNKUBR	0	pending	telegram_start	2026-08-20 04:27:52.486167+00	\N
78ce03b3-f24d-49b2-9fc6-946f201b3e03	144022504	764886234	G5ZNKUBR	0	pending	telegram_start	2026-08-20 04:29:34.896767+00	\N
4b574a5a-61b3-4a2c-b29d-84223834f9fd	144022504	8420420131	G5ZNKUBR	0	pending	telegram_start	2026-08-20 04:43:22.445358+00	\N
b6090d9b-3258-4c0c-a7b1-f786df4fbe5a	144022504	142190129	G5ZNKUBR	0	pending	telegram_start	2026-08-20 05:17:09.66406+00	\N
6d3f4c85-8e0f-45c6-b05f-b175ec4c7e77	144022504	459617908	G5ZNKUBR	0	pending	telegram_start	2026-08-20 05:49:57.506622+00	\N
5abd9e93-ab58-4ee8-93d3-209cd2bc4dd9	8420420131	8896834648	0u3KYyAT	0	pending	telegram_start	2026-08-23 15:26:01.860594+00	\N
9dd46937-81a5-4b9d-ad82-7a7057e2f516	8420420131	8357233221	0u3KYyAT	0	pending	telegram_start	2026-08-23 15:26:02.373813+00	\N
0c407633-e236-4087-a416-450c4849f5f7	144022504	210052469	G5ZNKUBR	0	pending	telegram_start	2026-08-25 13:35:28.955601+00	\N
69acf57a-1188-4401-83e0-635dd180b09f	671473327	940774022	7KWDJFVH	0	pending	telegram_start	2026-08-26 15:00:21.603589+00	\N
bbc40f9a-4478-4193-948a-634a7292c39a	8420420131	1036595048	0u3KYyAT	0	pending	telegram_start	2026-08-27 14:38:36.702376+00	\N
1ec6c178-ea7f-4cb1-86cd-03dbe1f14ba6	144022504	982576023	G5ZNKUBR	0	pending	telegram_start	2026-08-28 03:59:44.800759+00	\N
57dcfbc7-05b7-42d8-aea5-3514b883e1ee	8420420131	6264749288	0u3KYyAT	0	pending	telegram_start	2026-08-28 15:07:38.983648+00	\N
8b2c3c5f-3c9d-4057-9f58-8da637392ccb	435572800	8684261566	AR5962GR	0	pending	telegram_start	2026-09-02 04:31:40.84082+00	\N
f8cebe5f-18bf-4974-af4f-213ac1671919	144022504	2470029	G5ZNKUBR	0	pending	telegram_start	2026-09-07 02:02:31.377275+00	\N
1be88a4e-d20b-43ff-8292-4e2fe38abd17	144022504	103850635	G5ZNKUBR	0	pending	telegram_start	2026-09-07 11:26:27.068758+00	\N
3dd837b4-bad3-4621-8291-dca7f2ed5598	144022504	1697882482	G5ZNKUBR	0	pending	telegram_start	2026-09-07 20:11:36.475566+00	\N
3156d968-f17b-491f-82dd-ed15418dda64	8420420131	609390306	0u3KYyAT	0	pending	telegram_start	2026-09-17 12:08:17.751978+00	\N
964fcfd1-a91c-4826-b7ba-d878dcaa8ced	8420420131	635651868	0u3KYyAT	0	pending	telegram_start	2026-09-19 09:22:01.851946+00	\N
3512fb14-bbde-48c5-825c-c0420d1d694f	565855709	830744943	PG2KAQMR	0	pending	telegram_start	2026-09-19 13:20:01.980507+00	\N
4f2b136e-5bd7-47af-a0d0-13c48a2ec205	8420420131	479975306	0u3KYyAT	0	pending	telegram_start	2026-09-20 06:37:10.15302+00	\N
e5c7b389-7790-49d3-9a3c-60772ba490fe	8420420131	36445446	0u3KYyAT	0	pending	telegram_start	2026-09-23 08:59:45.915403+00	\N
9eea2aeb-8eaa-40cf-9188-9fb533109047	565855709	1406693245	PG2KAQMR	0	pending	telegram_start	2026-09-24 08:27:17.404515+00	\N
3ac9faa9-c343-4035-bc36-fef103df5322	8420420131	8016439369	0u3KYyAT	0	pending	telegram_start	2026-09-27 07:13:18.130638+00	\N
c17e79d7-8799-41ec-a4a1-62e22f51a75a	8420420131	8778306858	0u3KYyAT	0	pending	telegram_start	2026-09-27 16:21:50.180716+00	\N
ca20659a-2d38-4c09-b971-0c1cb9ede831	8420420131	565855709	0u3KYyAT	0	pending	quest_invite	2026-09-28 18:37:08.085711+00	\N
e049f269-8f19-4a03-8b3e-a80c12883b86	8420420131	7619113218	0u3KYyAT	0	pending	telegram_start	2026-09-30 17:12:18.885538+00	\N
b35961d1-8ab3-47b1-a7b0-8cc939b3d542	8420420131	8994710774	0u3KYyAT	0	pending	telegram_start	2026-10-04 10:24:40.914132+00	\N
c6869f8c-2341-4ef2-a169-c5b40c118f76	565855709	8886835967	PG2KAQMR	0	pending	quest_invite	2026-10-08 14:47:18.506437+00	\N
d3c12ef7-e08a-4d84-a2d4-724b21926e47	8420420131	417055688	0u3KYyAT	0	pending	telegram_start	2026-10-09 12:26:26.000601+00	\N
634435cb-e312-4072-9da8-386d83a9f86a	8420420131	468967673	0u3KYyAT	0	pending	telegram_start	2026-10-10 12:33:07.414729+00	\N
7c77cf8c-e5f6-4c7e-b64b-7026015445ef	8420420131	329151974	0u3KYyAT	0	pending	telegram_start	2026-10-14 13:59:51.922682+00	\N
cd8642b8-094f-4b4f-b934-68acd1e96197	8420420131	8148336328	0u3KYyAT	0	pending	telegram_start	2026-10-16 09:58:12.994051+00	\N
8bce547b-8f36-41c2-9bf6-30e02c80a64b	8420420131	217424785	0u3KYyAT	0	pending	telegram_start	2026-11-03 13:47:11.564274+00	\N
f21e71ae-f492-40a9-b1a1-44a5636d393b	8420420131	688934363	0u3KYyAT	0	pending	telegram_start	2026-11-03 13:47:35.292865+00	\N
05e42b1f-e8af-434e-a2a9-2290a90d74e2	8420420131	468902464	0u3KYyAT	0	pending	telegram_start	2026-11-03 13:48:05.913914+00	\N
c8967471-8a35-42eb-a8b3-e19b1c43b1ad	8420420131	311668439	0u3KYyAT	0	pending	telegram_start	2026-11-03 13:49:51.527421+00	\N
c7431724-9865-47e6-8877-01bf704f6e78	8420420131	568430382	0u3KYyAT	0	pending	telegram_start	2026-11-03 13:51:23.567206+00	\N
\.


--
-- Data for Name: referral_milestones; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.referral_milestones (referrer_id, milestone, bonus_amount, achieved_at) FROM stdin;
999700001	1	100	2026-12-15 02:21:07.823701+00
\.


--
-- Data for Name: rental_terms; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.rental_terms (id, band, min_days, max_days, discount_min, discount_max) FROM stdin;
96d6dc3b-079b-4352-b956-731fab724c76	two_weeks	14	29	0.15	0.25
9f077e4d-fb9f-4aac-b5e8-de9750980c45	month	30	\N	0.35	0.5
cabf7003-cb8a-43cf-9e0e-65de71b68e75	week	7	13	0.06	0.15
\.


--
-- Data for Name: sets; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.sets (id, name, description, icon, strains, total_price, discount_percent, target_mood, time_of_day, is_available, image_url, created_at, description_localized, video_url, name_en, description_en, strain_ids, accessory_ids, is_deal_of_day, total_weight_grams, badge, garden_eligible) FROM stdin;
e3293fbb-3a1c-41e9-89e8-b36ba26f506e	🥜 New at WoodyWeedPecker — Snickers Cake!	The perfect combo for your chill session.\n\n🍰 Snickers Cake — 250 THB\n☕ Any coffee\n🌿 Your favorite joint\n\nCoffee + Cake + Joint = 700 THB\n\nA rich dessert, freshly brewed coffee, and premium flower—the perfect recipe for a relaxing evening.\n\n📍Visit WoodyWeedPecker and treat yourself to our newest combo.		\N	750	5	\N	\N	f	/assets/uploads/3da43c42.webp	2026-07-19 15:55:27.408925	{}	\N	🥜 New at WoodyWeedPecker — Snickers Cake	The perfect combo for your chill session.\n\n🍰 Snickers Cake — 250 THB\n☕ Any coffee\n🌿 Your favorite joint\n\nCoffee + Cake + Joint = 700 THB\n\nA rich dessert, freshly brewed coffee, and premium flower—the perfect recipe for a relaxing evening.\n\n📍Visit WoodyWeedPecker and treat yourself to our newest combo.	{}	{}	f	0	special	t
6e207146-dcf2-4b97-ae98-808126c0e7cd	Hash Rockets	🚀 Hash Rockets — premium power packed into every pre-roll.\n\nEach Hash Rocket is a 1-gram premium pre-roll, crafted for those who appreciate exceptional quality.\n\nInside every pre-roll:\n\n* 🌿 0.5 g of premium cannabis flower\n* 🫧 0.5 g of Bubble Hash\n\nThis balanced blend delivers richer flavor, enhanced terpene expression, and a stronger, longer-lasting experience than a standard pre-roll.\n\nAvailable flavors:\n\n* 🍇 Grape Crush (Indica)\n* 🩸 Tiger Blood (Sativa)\n* 🌴 Tropic Thunder (Hybrid)\n\nHash Rockets — take your pre-roll experience to the next level.		\N	1100	10	\N	\N	t	/assets/uploads/48688ca9.webp	2026-07-24 09:09:04.24197	{}	\N	\N	🚀 Hash Rockets — premium power packed into every pre-roll.\n\nEach Hash Rocket is a 1-gram premium pre-roll, crafted for those who appreciate exceptional quality.\n\nInside every pre-roll:\n\n* 🌿 0.5 g of premium cannabis flower\n* 🫧 0.5 g of Bubble Hash\n\nThis balanced blend delivers richer flavor, enhanced terpene expression, and a stronger, longer-lasting experience than a standard pre-roll.\n\nAvailable flavors:\n\n* 🍇 Grape Crush (Indica)\n* 🩸 Tiger Blood (Sativa)\n* 🌴 Tropic Thunder (Hybrid)\n\nHash Rockets — take your pre-roll experience to the next level.	{}	{}	f	0	none	t
f877f94e-cb2b-4c88-a34c-d31d82fe32bc	👑 Kiefez Glass Tip Blunt	👑 Kiefez Glass Tip Blunt — the ultimate premium infused blunt.\n\nBuilt for true connoisseurs, the Kiefez Glass Tip Blunt is a 2-gram infused hemp blunt featuring premium flower, golden kief, and a luxury glass tip for the smoothest smoking experience.\n\nInside every blunt:\n\n* 🌿 2 grams of premium cannabis flower\n* ✨ Golden Kief coating for enhanced potency and richer flavor\n* 🍃 Natural Hemp Blunt wrap\n* 💎 Reusable Glass Tip for a cooler, smoother draw and exceptional terpene flavor\n* 🔥 Slow Burn for an even, long-lasting session\n\nThis is Kiefez’s flagship blunt—crafted for those who appreciate top-tier quality, bold flavor, and a premium smoking experience.\n\nAvailable strains:\n🐐 Goat Gas (R.B. Kush) – Relax\n🐎 Bronco Blaze (Citrus Fuel) – Uplift\n\n2 grams of premium flower, infused to perfection. Experience the next level with Kiefez Glass Tip Blunts.		\N	1800	10	\N	\N	t	/assets/uploads/a551dc08.webp	2026-07-24 09:13:52.626924	{}	\N	👑 Kiefez Glass Tip Blunt 	👑 Kiefez Glass Tip Blunt — the ultimate premium infused blunt.\n\nBuilt for true connoisseurs, the Kiefez Glass Tip Blunt is a 2-gram infused hemp blunt featuring premium flower, golden kief, and a luxury glass tip for the smoothest smoking experience.\n\nInside every blunt:\n\n* 🌿 2 grams of premium cannabis flower\n* ✨ Golden Kief coating for enhanced potency and richer flavor\n* 🍃 Natural Hemp Blunt wrap\n* 💎 Reusable Glass Tip for a cooler, smoother draw and exceptional terpene flavor\n* 🔥 Slow Burn for an even, long-lasting session\n\nThis is Kiefez’s flagship blunt—crafted for those who appreciate top-tier quality, bold flavor, and a premium smoking experience.\n\nAvailable strains:\n🐐 Goat Gas (R.B. Kush) – Relax\n🐎 Bronco Blaze (Citrus Fuel) – Uplift\n\n2 grams of premium flower, infused to perfection. Experience the next level with Kiefez Glass Tip Blunts.	{}	{}	f	0	limited	t
65dd71bd-b223-48ef-8846-3847e6988d10	WOODY FLAVOR COLLECTION 🍒🍋	5 сортов × 2 г = 10 г\n\n💰 Цена: 3 500 ฿\n5 300 ฿ | Экономия 1 800 ฿ (34%)\n\nКоллекция из пяти сортов с яркими фруктовыми, ягодными и десертными ароматами.\n\n🌿 Состав набора:\n\n🍋🍒 Lemon Cherry Gelato — 2 г\nВишня, лимонная цедра, сливочное мороженое.\n\n❄️🍒 Sub-Zero Cherry — 2 г\nСладкая вишня, ягоды, свежие нотки.\n\n🍬 Runtz Buttonz — 2 г\nФруктовые конфеты, виноград, сливочные оттенки.\n\n🍭 Dipz — 2 г\nЯгоды, сладкий десерт, лёгкие газовые нотки.\n\n🍊🍒 Tropicana Cherry — 2 г\nТропические фрукты, вишня, цитрус.		\N	5300	34	\N	\N	t	/assets/uploads/91a58419.webp	2026-10-09 06:46:59.624254	{}	\N	WOODY FLAVOR COLLECTION 🍒🍋	5 STRAINS × 2G = 10G\n\n💰 PRICE: 3,500 THB\n5,300 THB | SAVE 1,800 THB (34%)\n\nFive distinctive cultivars featuring fruity, berry and dessert-inspired aromas.\n\n🌿 WHAT’S INSIDE:\n\n🍋🍒 Lemon Cherry Gelato — 2G\nSweet Cherry, Lemon Zest, Creamy Gelato.\n\n❄️🍒 Sub-Zero Cherry — 2G\nSweet Cherry, Berries, Fresh Notes.\n\n🍬 Runtz Buttonz — 2G\nFruity Candy, Sweet Grape, Creamy Notes.\n\n🍭 Dipz — 2G\nSweet Berries, Dessert, Light Gas.\n\n🍊🍒 Tropicana Cherry — 2G\nTropical Fruit, Cherry, Citrus.	{3d6c2e02-26d3-4d69-9897-85b458e39326,8915fd5e-3387-48e8-9ec2-c864341b0b76,7c75806d-3743-4e17-a288-df7e4a3a8e89,8cf3fa00-294a-49f1-ad3a-e8511d22c5c6,c25e43c7-2451-45a5-a0ef-875bbf94a92b}	{}	f	10	limited	t
e587efdd-7f25-4c04-942d-dde6095b7d6b	WOODY PREMIUM SELECTION 👑	5 сортов × 2 г = 10 г\n\n💰 Цена набора: 4 000 ฿\n\n🌿 Состав набора:\n\n🍋 Super Lemon Haze — 2 г\nЯркий лимон, цитрусовая цедра, свежие травяные нотки.\n\n🍒 King juice — 2 г\nСпелая вишня, сладкие фрукты, сливочные оттенки.\n\n💎 MAC-1 — 2 г\nЦитрус, хвоя, сливочная сладость и землистые нотки.\n\n🔫 Colt 45 — 2 г\nСвежий цитрус, хвоя, пряные травы, лёгкие газовые нотки.\n\n🍏 Green Apple Kush — 2 г\nЗелёное яблоко, кисло-сладкие конфеты, цитрус и хвоя.		\N	6000	33	\N	\N	t	/assets/uploads/6e1835a3.webp	2026-10-09 07:07:14.504176	{}	\N	WOODY PREMIUM SELECTION 👑	5 STRAINS × 2G = 10G\n\n💰 SET PRICE: 4,000 THB\n\n🌿 WHAT’S INSIDE:\n\n🍋 Super Lemon Haze — 2G\nFresh Lemon, Citrus Zest, Herbal Notes.\n\n🍒 King juice — 2G\nRipe Cherry, Sweet Fruit, Creamy Notes.\n\n💎 MAC-1 — 2G\nCitrus, Pine, Creamy Sweetness, Earthy Notes.\n\n🔫 Colt 45 — 2G\nFresh Citrus, Pine, Herbal Spice, Light Gas.\n\n🍏 Green Apple Kush — 2G\nGreen Apple, Sweet & Sour Candy, Citrus, Pine.	{5a9dcd0b-1e27-4961-821d-dcb359698508,eff225b5-56e1-47f9-b3da-0e6969ec2403,e3077e2b-b83f-4f58-aef9-a940828e8416,576bf586-eb34-4e6b-8d81-edf1f85b3562,7ca37991-d52e-444f-89ce-3efb82c15870}	{}	f	10	limited	t
0eb37bbb-3d7d-4c95-bfbf-e572f119fedb	WOODY EXOTIC SELECTION 🌴	5 сортов × 2 г = 10 г\n\n💰 Цена: 3 200 ฿\n5 000 ฿ | Экономия 1 800 ฿ (36%)\n\nКоллекция из пяти сортов с яркими цитрусовыми, фруктовыми, пряными и десертными ароматами.\n\n🌿 Состав набора:\n\n🍊 Agent Orange — 2 г\nСвежий апельсин, цитрус, сладкие нотки.\n\n🍬 Dipz — 2 г\nЯгоды, сладкий десерт, сливочные оттенки.\n\n🍌 Banana Hammock — 2 г\nСпелый банан, тропические фрукты, кремовая сладость.\n\n🍋 LSD 25 — 2 г\nЦитрус, пряные травы, землистые нотки.\n\n🍊 Orange Bud — 2 г\nСладкий апельсин, цитрус, лёгкие специи.		\N	5000	36	\N	\N	t	/assets/uploads/b6401703.webp	2026-10-09 07:11:57.88177	{}	\N	WOODY EXOTIC SELECTION 🌴	5 STRAINS × 2G = 10G\n\n💰 PRICE: 3,200 THB\n5,000 THB | SAVE 1,800 THB (36%)\n\nA collection of five distinctive cultivars featuring bright citrus, fruity, spicy and dessert-inspired aromas.\n\n🌿 WHAT’S INSIDE:\n\n🍊 Agent Orange — 2G\nFresh Orange, Citrus, Sweet Notes.\n\n🍬 Dipz — 2G\nSweet Berries, Dessert, Creamy Notes.\n\n🍌 Banana Hammock — 2G\nRipe Banana, Tropical Fruit, Creamy Sweetness.\n\n🍋 LSD 25 — 2G\nCitrus, Herbal Spice, Earthy Notes.\n\n🍊 Orange Bud — 2G\nSweet Orange, Citrus, Light Spice.	{3d6c2e02-26d3-4d69-9897-85b458e39326,21425064-8687-42a5-a7bc-83875c7091fe,52b8e389-0f7b-45ab-aa7c-96acab315b13,a6c7a001-1c08-482e-88e5-be466924dee0,bf7341fd-2bd9-4249-8319-6875e9dc54ef}	{}	f	10	limited	t
bbe3d4e0-48ad-4f2b-8f1f-cd9268b63ffd	Lieges infused Blunts	🔥 Kiefez Infused Blunts — bigger, bolder, and crafted for a premium experience.\n\nLooking for something beyond a standard pre-roll? Kiefez delivers a 1.5-gram infused hemp blunt designed for those who appreciate exceptional flavor and long-lasting enjoyment.\n\nEach Kiefez features:\n\n* 🌿 Premium cannabis flower\n* ✨ Coated with Golden Kief for enhanced potency and rich flavor\n* 🍃 Natural Hemp Blunt wrap\n* 🔥 Slow Burn technology for an even, extended smoke\n\nAt 1.5 grams, it’s perfect for sharing or enjoying a longer session without compromising quality.\n\nAvailable flavors:\n🦁 Monster Booster\n🐂 Ox Berry\n🐯 Tiger Tangie\n🍇 Gorilla Grape\n🥭 Tropic Crush and more.\n\nKiefez Infused Blunts — premium flower, golden kief, smooth slow burn, and an unforgettable smoking experience.		\N	1500	30	\N	\N	t	/assets/uploads/d2e5fe32.webp	2026-07-24 09:11:38.627576	{}	\N	Lieges infused Blunts	🔥 Kiefez Infused Blunts — bigger, bolder, and crafted for a premium experience.\n\nLooking for something beyond a standard pre-roll? Kiefez delivers a 1.5-gram infused hemp blunt designed for those who appreciate exceptional flavor and long-lasting enjoyment.\n\nEach Kiefez features:\n\n* 🌿 Premium cannabis flower\n* ✨ Coated with Golden Kief for enhanced potency and rich flavor\n* 🍃 Natural Hemp Blunt wrap\n* 🔥 Slow Burn technology for an even, extended smoke\n\nAt 1.5 grams, it’s perfect for sharing or enjoying a longer session without compromising quality.\n\nAvailable flavors:\n🦁 Monster Booster\n🐂 Ox Berry\n🐯 Tiger Tangie\n🍇 Gorilla Grape\n🥭 Tropic Crush and more.\n\nKiefez Infused Blunts — premium flower, golden kief, smooth slow burn, and an unforgettable smoking experience.	{}	{}	f	0	none	t
\.


--
-- Data for Name: share_events; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.share_events (id, telegram_id, channel, content_kind, content_id, shared_at, source) FROM stdin;
bf2da6d6-a839-4913-a357-10ad16744850	8420420131	telegram_chat	garden	garden	2026-08-13 14:52:58.241+00	\N
5af265c6-35ed-48ed-9cbb-66c5a7aeadf0	8420420131	telegram_chat	garden	garden	2026-08-18 12:36:36.957+00	\N
0704dcbe-a533-417e-89e7-2f91d2b36ec1	311668439	telegram_chat	garden	garden	2026-08-21 09:17:58.679+00	\N
64e0ae62-7e9b-413b-9fe3-d10805cd6516	144022504	telegram_chat	garden	garden	2026-08-23 10:48:11.622+00	\N
a25a5287-baee-47c6-8eae-c2ec805bbd63	144022504	telegram_chat	garden	garden	2026-08-23 10:48:16.605+00	\N
b25af398-904e-422d-ac1f-48c7f6c06a8a	8420420131	telegram_chat	garden	garden	2026-08-28 10:00:47.665+00	\N
10ec1156-6f24-4006-b0c1-9b92b3c32e20	8357233221	telegram_chat	garden	garden	2026-08-31 17:10:04.359+00	\N
fd092fa7-30e1-4cda-84cd-d2d9036e635d	8357233221	telegram_chat	garden	garden	2026-08-31 17:10:05.164+00	\N
6625509e-021d-4817-bdc0-89659b288eda	311668439	telegram_chat	garden	garden	2026-09-20 15:32:09.329+00	\N
fa769a6b-4cbc-4512-910d-04848f554803	565855709	telegram_chat	garden	garden	2026-09-25 16:16:47.218+00	\N
\.


--
-- Data for Name: stars_idempotency_keys; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.stars_idempotency_keys (external_tx_id, telegram_id, amount, created_at) FROM stdin;
7c411af2-f897-4b3f-8d87-871457f9ec80	311668439	1	2026-07-15 11:54:46.992976+00
ce560436-e8ca-4e16-9699-8217f5c2072a	311668439	1	2026-07-15 11:54:54.721083+00
c54e6af0-4f97-4fba-b48e-18dc9757bd7b	311668439	1	2026-07-15 11:55:02.770704+00
5b502afe-8684-45c8-b8b9-93dba9f76c3f	311668439	1	2026-07-15 11:55:14.947954+00
e27f8d95-a850-4c63-a9ad-be6aa4604a33	311668439	1	2026-07-15 11:55:23.117368+00
15850a39-286c-4a5e-a39d-0425362c93db	311668439	1	2026-07-15 11:55:29.352862+00
142c4c19-5c14-4266-9dad-75065e0a9926	311668439	1	2026-07-15 11:55:35.726163+00
fdefe4a9-69a8-4f99-801b-4c1ae35b9af9	311668439	1	2026-07-15 11:55:50.427028+00
dca96bd7-3ced-4233-86ae-26c011edc46d	311668439	1	2026-07-15 11:55:57.992127+00
d40c8418-df3f-4821-a295-d4e14e62be5e	311668439	1	2026-07-15 11:56:06.564793+00
63a69b29-9d71-4327-aca0-8dce9b2bfa8a	311668439	1	2026-07-15 11:56:13.733111+00
cb6a7fae-d6db-4880-b9fe-661dbbd24b31	8420420131	1	2026-07-15 11:56:14.589042+00
477a0279-ff03-470c-b5cb-f9479d49bc27	311668439	1	2026-07-15 11:56:32.350844+00
4cb677c4-d3e6-4a6c-8b3b-e83c58e3bc3e	8420420131	1	2026-07-15 11:56:32.716512+00
69102bd4-6953-49cd-8993-5e9c83e1f642	311668439	1	2026-07-15 11:56:36.324444+00
83b72ba9-d297-4021-a1c3-c6370aed5349	8420420131	1	2026-07-15 11:56:37.401226+00
79c1b47e-5457-46bb-ad9a-1d6430b84e9f	8420420131	1	2026-07-15 11:56:44.29213+00
de7333c1-cf27-43bf-adf3-04a8295df94b	8420420131	1	2026-07-15 11:56:48.079794+00
d4f908a8-b459-48d6-8610-d39d08021249	311668439	1	2026-07-15 11:57:20.929404+00
3e2535f9-74ee-4972-b688-f33ead297fa2	8420420131	3	2026-07-15 11:57:25.006785+00
767dd18d-ef43-4bb3-8013-c2e28a242001	8420420131	3	2026-07-15 11:57:25.635618+00
394cd133-77c1-4acf-ba7f-3880f0ebb536	311668439	1	2026-07-15 11:57:26.873812+00
52c15e00-9ee3-49a2-ba60-934614a33c2c	8420420131	3	2026-07-15 12:25:52.9137+00
dc96482a-850c-4823-a4eb-269f04c451cc	8420420131	3	2026-07-15 12:25:55.667664+00
22f9a587-5e5e-4a5b-abb5-3e554a4f8530	8420420131	3	2026-07-15 12:25:56.165038+00
b66ff04d-a4d9-4657-a47b-292dbb1377d7	8420420131	3	2026-07-15 12:25:56.477113+00
93c31e28-bed9-4bb4-a446-5acdbcfaf3d7	8420420131	1	2026-07-15 12:26:24.677022+00
5c21818a-3889-4e3e-a580-2d563ee5c3d0	8420420131	1	2026-07-15 12:26:29.643199+00
372f1679-b1f7-4676-aa6d-f5fdc3ce7e88	8420420131	1	2026-07-15 12:27:18.268444+00
81a8466a-de98-4474-8e48-98a8d1603514	8420420131	1	2026-07-15 12:27:25.051509+00
cb22fc36-824c-408c-b648-98bd005084e4	8420420131	1	2026-07-15 12:27:51.765911+00
b8073a9b-ac0c-428f-81da-0c1f74c59f40	8420420131	1	2026-07-15 12:28:05.395437+00
2c6c90da-324a-446e-8c02-6a4939885093	8420420131	1	2026-07-15 12:28:12.014518+00
d09f5b2f-f0e1-4998-8577-72932bcc6a7a	8420420131	1	2026-07-15 12:28:18.993835+00
1c590267-fe00-42d9-ac6f-133c27a5a0f4	8420420131	1	2026-07-15 12:28:25.3969+00
c758938e-4382-4085-b47a-d8f96854d9c9	8420420131	1	2026-07-15 12:28:32.749278+00
c969ec63-66b3-4c76-b37d-3790f44b61b6	8420420131	1	2026-07-15 12:29:01.779621+00
c1bb97bb-03a9-44eb-b729-ce88414e58a4	8420420131	1	2026-07-16 07:25:04.209033+00
1d5619ee-c053-4ffe-a6e5-f606f3ad75f1	8420420131	1	2026-07-16 07:25:09.173296+00
c9b11904-1685-4c1f-89f8-e3241c1da088	8420420131	1	2026-07-16 07:25:25.729776+00
77b55884-a84a-41e3-860c-06e56c149e7f	8420420131	1	2026-07-16 07:25:32.887841+00
cba7113f-1178-47ec-8d33-5b6623ff434e	8420420131	1	2026-07-16 07:25:37.340118+00
ba7484cb-5377-4f26-a007-e1e5e1d26cc7	8420420131	3	2026-07-16 07:25:50.046706+00
4547b255-27f6-4c43-bdd6-1a55a5ae1cff	8420420131	3	2026-07-16 07:25:55.088038+00
5116c05c-c155-42bc-aea7-59eab08f4d76	8420420131	3	2026-07-16 07:25:56.13703+00
9e0bcfac-de4f-495c-b1f2-7efa7789301d	8420420131	3	2026-07-16 07:26:01.326753+00
b57dd131-4a4d-496a-8882-aafa70392f4a	8420420131	3	2026-07-16 07:26:01.806447+00
dafcef2e-71b9-4bbd-a0e1-2d53eb5d8f79	8420420131	3	2026-07-16 07:26:04.055892+00
e740f87e-7957-4c6d-b0c9-a440d57fb927	144022504	2	2026-08-12 07:49:09.663651+00
3d972146-370c-474e-a995-36a6522b75bb	8420420131	1	2026-08-12 08:48:19.240427+00
daaa3c42-f2a6-4df8-b69d-09c6a7666bda	8420420131	2	2026-08-12 08:49:04.856879+00
7a1a133d-e853-4e80-bab9-41cd15028a22	8420420131	6	2026-08-12 08:49:20.168258+00
d5e87fe1-7c9d-427e-94a9-43320a73b0ab	8420420131	21	2026-08-12 08:49:49.968833+00
00f44f4d-3aac-4c62-a456-967fa6ac879e	8420420131	12	2026-08-12 09:38:53.103727+00
535a5e06-5a1b-4099-b104-b3adeedd88fa	229866794	8	2026-08-12 09:44:08.140768+00
0d1460d6-0228-47a0-91e8-1863b44392e4	8420420131	1	2026-08-12 09:49:35.650757+00
7d1259de-6767-441c-b972-d30c9bfabfdc	8420420131	15	2026-08-12 09:49:55.835778+00
d3a1f3d3-2ee4-4068-938b-155f37979fd2	8420420131	4	2026-08-12 14:51:56.765573+00
7f375a77-5aee-4bd7-8f07-5519f57382cc	144022504	9	2026-08-12 15:55:19.172832+00
7c3d13df-03b8-436f-b9e5-8b3caeedc6c3	144022504	4	2026-08-12 15:55:28.495133+00
9528eb37-1801-4b17-841c-857cd87e8a4b	144022504	1	2026-08-12 15:55:36.994569+00
3e64d55d-d5b0-4a7c-b5e0-7b4523e151a5	8420420131	6	2026-08-12 17:04:06.708952+00
bd9baedf-e7b5-4400-bea7-f43ebe80e9ca	8420420131	8	2026-08-12 17:04:22.938883+00
60549eff-45c6-426a-bef3-f947a62729ff	8420420131	1	2026-08-12 17:04:25.777021+00
7835f867-606d-477d-b9aa-096cf167a107	8420420131	17	2026-08-12 17:04:48.784937+00
5e9bc0c7-8735-4686-b046-3f789d265a6c	8420420131	16	2026-08-12 17:05:08.979598+00
2ae9faff-98ca-4b76-8605-a4cb69289388	8420420131	8	2026-08-12 17:05:22.297825+00
bf57f97d-ae75-4a8f-a663-e00bd891c8e0	8420420131	18	2026-08-12 17:05:43.149451+00
ad8adeea-37ee-44a7-b722-20da00d39f45	8420420131	15	2026-08-12 17:06:04.984847+00
44a99735-c918-48c0-a56a-7a792d85c2b4	8420420131	2	2026-08-12 17:06:11.027749+00
5607c9dc-6d04-43ad-82e2-1f20ccf9aaa1	8420420131	12	2026-08-12 17:06:30.387418+00
aed03416-8737-47c1-9e49-d15a9d7475e1	8420420131	22	2026-08-12 17:07:03.940188+00
cb81118a-ca51-46c4-a672-7e4fc81f392f	250330133	2	2026-08-18 15:12:21.043199+00
2ab367a4-1b43-4862-96ec-1238ab604765	8420420131	1	2026-08-19 12:08:32.544008+00
3276df17-b05d-45a2-8824-bf4d3bbc748d	8420420131	3	2026-08-19 12:08:35.387411+00
69bdbd46-42a7-480b-9c4e-ad0a3e866611	8420420131	3	2026-08-19 12:08:35.823735+00
afa5facb-0430-47c5-850f-ccd24503172b	565855709	11	2026-08-20 01:42:26.22559+00
4e002751-5158-4648-ae0d-2fecae25e6c7	565855709	11	2026-08-20 01:42:42.696852+00
7eb972d2-24e2-4a1b-b2e6-51d1a3c88740	565855709	1	2026-08-20 01:43:33.30486+00
c264f55e-b90a-4855-a444-f25cafee7f19	565855709	1	2026-08-20 01:43:38.939405+00
2e9634de-25bf-4a57-8b30-0983c2917dd3	229866794	3	2026-08-20 09:43:07.869781+00
88e21d61-f347-4450-b6d5-e8d2f8f70769	8420420131	7	2026-08-25 17:22:00.354866+00
3747680a-d9df-4e74-b20d-fc75da516622	8420420131	9	2026-08-25 17:22:16.429153+00
00b835aa-45fd-436e-bf13-7d0153d987cf	8420420131	14	2026-08-25 17:22:34.902051+00
0701adfb-5a56-4052-9440-3d1e4d066676	8420420131	3	2026-08-25 17:22:44.178878+00
1dfb83eb-113d-4080-8a04-8c07cffce161	8420420131	26	2026-08-25 17:23:13.983644+00
693e60d9-8260-4116-b349-ac44bd00151e	8420420131	20	2026-08-25 17:23:37.123334+00
d36fded4-c403-41c1-8c34-5e7b16eafe85	8420420131	3	2026-08-25 17:23:46.704205+00
4b96568a-c019-4b3f-9b9b-b61db616734f	8420420131	3	2026-08-25 17:23:48.136488+00
6c3c85af-da8e-4043-9b8c-c58b772cb30f	8420420131	3	2026-08-25 17:24:08.688132+00
208ce982-89d0-4d22-8615-c3fd293f4f40	8420420131	3	2026-08-25 17:24:27.848124+00
0d0a580b-f815-4498-bc83-44505f8c883e	8420420131	3	2026-08-25 17:24:35.909141+00
6f71a640-64e9-49a4-9161-0e2b096f2f28	8420420131	3	2026-08-25 17:24:52.09611+00
c6627158-4dbc-48ab-bb29-f36fd7551bf3	8420420131	3	2026-08-25 17:24:56.14153+00
fb5bbfd2-6bd9-4446-ae4a-dd30a37e6b75	8420420131	3	2026-08-25 17:25:07.070278+00
01450916-e360-4d33-921e-129d48f0bca5	8420420131	3	2026-08-25 17:23:55.290678+00
de37405c-362e-47e0-ad32-221b6ea8f90c	8420420131	3	2026-08-25 17:23:54.800632+00
fa5f89fa-743e-4153-835b-50daf7926f1d	8420420131	3	2026-08-25 17:24:08.072399+00
db627262-15c9-4805-b294-123fe1babce9	8420420131	3	2026-08-25 17:24:26.982001+00
4a557718-d41f-4ea9-872c-c27f7b5da310	8420420131	3	2026-08-25 17:24:26.428604+00
66136a19-806e-45c1-85a0-67a44eb29efc	8420420131	3	2026-08-25 17:24:27.450235+00
b07d8628-f985-45a6-b6df-6ff62020f11c	8420420131	3	2026-08-25 17:24:37.623687+00
6784ddfa-1d7a-46cf-9baa-3369a56c8ffc	8420420131	3	2026-08-25 17:24:43.030927+00
83a9bed7-da5b-4821-b635-b22ac17bffc8	8420420131	3	2026-08-25 17:24:43.288965+00
436c1858-76e5-4624-9e7a-0dfe381d9618	8420420131	3	2026-08-25 17:24:51.130745+00
ce66fe78-55f7-40ad-839d-f843f3b9e858	8420420131	3	2026-08-25 17:24:52.579779+00
0bd540af-cd2e-4dcc-b1bd-fe2d4acb79cd	8420420131	3	2026-08-25 17:24:54.792409+00
7ae1f26e-c3ef-4c91-9f78-568e6ae15d41	8420420131	3	2026-08-25 17:24:55.665846+00
dbf9e841-1c66-412b-ba34-5b6cc2a33616	8420420131	3	2026-08-25 17:25:02.843856+00
b8736e4c-6846-42aa-a4d4-6b91f25b7337	8420420131	3	2026-08-25 17:25:03.273259+00
cd088a1c-0a15-4a5d-84d6-9441c51712b0	8420420131	3	2026-08-25 17:25:10.961437+00
f50a2c66-9f87-4aa3-9204-866528fab453	8420420131	3	2026-08-25 17:25:11.840379+00
ec24fb1d-76bf-4230-84ef-7d2c6cb69829	8420420131	3	2026-08-25 17:25:12.763851+00
89898a19-d77f-420b-a615-03739914e2d1	8420420131	3	2026-08-25 17:25:20.020072+00
50df5e91-ed4b-4be0-a501-5a1e83d32d32	8420420131	3	2026-08-25 17:25:23.050498+00
2024213c-48b5-4688-8364-f7cd368f2916	8420420131	3	2026-08-25 17:25:26.867956+00
5ad6b108-4f29-4e5e-b1eb-4074e168a9a4	8420420131	3	2026-08-25 17:25:30.910843+00
1fe650e0-6b6e-4ae6-be55-24545d4f9585	8420420131	3	2026-08-25 17:24:35.031166+00
39469000-7125-436d-9d26-2096fc768962	8420420131	3	2026-08-25 17:24:55.201007+00
e0574b22-f19d-40ee-b8a4-22df9becf899	8420420131	3	2026-08-25 17:25:03.826573+00
6de1623b-871a-4a6a-b59c-71e442d2df0f	8420420131	3	2026-08-25 17:25:16.709424+00
400e9040-766d-4eb9-9480-1e87df950e69	8420420131	3	2026-08-25 17:25:27.364617+00
90180f9c-04d9-4d87-ab33-40d9e133ff36	8420420131	3	2026-08-25 17:24:35.412613+00
fce9eb4e-186a-4cf3-b4f2-a2ab56d27837	8420420131	3	2026-08-25 17:25:18.955611+00
56e0091c-5324-45b3-bedc-dd0de3f40807	8420420131	3	2026-08-25 17:25:31.378012+00
201f8153-982c-471f-8311-f01d0aa35eb3	8420420131	3	2026-08-25 17:25:31.87077+00
ac3eda1b-46c6-40c2-b71a-28a730fd14be	8420420131	3	2026-08-25 17:25:34.961234+00
51571471-26ee-4dc5-836f-36ac38349744	8420420131	3	2026-08-25 17:25:35.465089+00
79a891c5-66b3-4fc3-a3fe-45fd3c63e361	8420420131	3	2026-08-25 17:25:39.028039+00
431d1ff6-73ec-40ac-8946-1b4f71bf737f	8420420131	3	2026-08-25 17:25:39.479899+00
96764566-28c6-4381-8722-412b7cee49f6	8420420131	3	2026-08-25 17:25:43.074372+00
e14368dd-f03a-400a-b663-b7115b0620ed	8420420131	3	2026-08-25 17:25:44.095675+00
676f31e3-d363-4bf9-9dd2-f3bc66170bb9	8420420131	3	2026-08-25 17:25:47.091383+00
775e10f3-865e-432a-b798-faf4ac21f3c1	8420420131	3	2026-08-25 17:25:47.766493+00
5f9c88f4-69cf-4a6e-b2ab-755a495dc342	8420420131	3	2026-08-25 17:25:51.108445+00
d601ff58-9717-48b7-aa94-4e8455e1cf79	8420420131	3	2026-08-25 17:25:51.595059+00
3958159b-e532-4546-83ad-0bf26b354a41	8420420131	3	2026-08-25 17:25:54.985433+00
4688027b-a43a-464a-80c9-ddffd2286aec	8420420131	3	2026-08-25 17:25:55.505286+00
5efb4d58-85b6-4713-bd40-39b16c4930f0	8420420131	3	2026-08-25 17:25:59.124991+00
113af0f3-dd3a-4934-a997-3a227a1dd0c2	8420420131	3	2026-08-25 17:26:03.313384+00
1306235b-c47f-4074-bd54-4bfbbc78c8e4	8420420131	3	2026-08-25 17:26:03.943795+00
291d6941-46ea-4c65-9632-11eb328f02f5	8420420131	3	2026-08-25 17:26:04.540909+00
561a3ecb-306e-4ab6-9cd4-f01022b006e7	8420420131	3	2026-08-25 17:26:07.130768+00
fbd9f5b0-3524-42f7-a15c-e83aabd57487	8420420131	3	2026-08-25 17:26:11.066299+00
60723aa4-43e5-4776-a3c7-30b42bbba778	8420420131	3	2026-08-25 17:26:12.035023+00
bd68e43d-8a82-483b-9e1d-97858539874f	8420420131	3	2026-08-25 17:26:11.555394+00
bdac9bb3-205a-4dbc-9ee3-ab2f441c8e09	8420420131	3	2026-08-25 17:26:18.432725+00
8ca14192-4b1b-445e-a0c7-ee5fe91a626e	8420420131	3	2026-08-25 17:26:23.462208+00
639b0c5c-d4e0-4263-8a3e-9b2ec3ad44ee	8420420131	3	2026-08-25 17:26:24.03547+00
12192d70-a07e-4302-b135-9cb98814087e	8420420131	3	2026-08-25 17:26:27.366472+00
4791c188-b511-4923-ab2f-78c4b8afedd3	8420420131	3	2026-08-25 17:26:28.196235+00
600cf75e-9cac-4bf3-9c6c-430b19348452	8420420131	3	2026-08-25 17:26:31.191332+00
458771a6-567b-420d-a7a0-79148179456a	8420420131	3	2026-08-25 17:26:35.023795+00
9def1c30-72d7-4edb-b3d5-1b72d56b654c	8420420131	3	2026-08-25 17:26:35.823903+00
3641cb7e-597a-4aa0-9ccb-0afec47742c5	8420420131	3	2026-08-25 17:26:36.574337+00
2bf38915-cae8-4777-ada5-fe36617a8c21	8420420131	3	2026-08-25 17:26:40.146084+00
7accda33-7435-450b-b072-793ac15daa9d	8420420131	3	2026-08-25 17:26:43.002952+00
b297e677-ec48-44df-88d2-f5fbfaa1eed3	8420420131	3	2026-08-25 17:26:43.991382+00
21dcc67f-faeb-45cf-8c94-f736c3927acf	8420420131	3	2026-08-25 17:26:43.510968+00
5c521867-97b7-4b3e-8b46-2b034243b1fb	8420420131	3	2026-08-25 17:26:48.808517+00
bd15b89d-1092-4647-8a70-09f6ab380f4f	8420420131	3	2026-08-25 17:26:51.012309+00
d8187d66-7ff5-435f-98ae-2a457446ebda	8420420131	3	2026-08-25 17:26:51.665814+00
c46b64b8-5008-4342-9708-127ed4c73c60	8420420131	3	2026-08-25 17:26:52.264492+00
21fe42c5-cfc6-4e60-9160-cfbe622242da	8420420131	3	2026-08-25 17:26:55.144905+00
fc285e08-a7c7-42d9-b6d1-81a5bff0c9cb	8420420131	3	2026-08-25 17:26:58.988113+00
68eca690-fcfa-4032-a007-330da6d7932e	8420420131	3	2026-08-25 17:26:59.651804+00
c702c9a2-8446-492c-aa05-eba4f1886975	8420420131	3	2026-08-25 17:27:00.129098+00
21cf5490-fead-4e75-acee-e0e91913105b	8420420131	3	2026-08-25 17:27:04.204645+00
0dd44e0a-e86f-47fb-950c-5b0a531985b7	8420420131	3	2026-08-25 17:27:07.227781+00
98ba04b1-a3e2-4159-908e-39485259b9a1	8420420131	3	2026-08-25 17:27:11.090453+00
2bd5ba4c-0f56-4aca-9795-c4b571329f7a	8420420131	3	2026-08-25 17:27:11.571484+00
1e77ef98-e74d-4292-949a-e192dee86792	8420420131	3	2026-08-25 17:27:15.124435+00
84e5c8b4-5e52-4713-b78a-43e6ac91ff74	8420420131	3	2026-08-25 17:27:15.74339+00
ee4b485b-004d-40e3-9068-638831b30d7c	8420420131	3	2026-08-25 17:27:55.611037+00
094671ec-30e8-4bb0-9d73-6e3a331a0345	8420420131	3	2026-08-25 17:27:56.391566+00
46796371-3de7-4483-a15c-ff7947e9c066	8420420131	3	2026-08-25 17:27:57.338717+00
faaf592f-2f74-4406-8632-54f01bb27382	8420420131	3	2026-08-25 17:27:57.942241+00
b189da2e-e276-41d5-b8fc-71fe923223b3	8420420131	3	2026-08-25 17:28:03.3741+00
92c9a160-7b29-407a-b3b2-366301db9437	8420420131	3	2026-08-25 17:28:04.287479+00
d23029ca-e8d2-46d9-b48f-feada2c7d739	8420420131	3	2026-08-25 17:28:07.188378+00
63ed0887-caea-4ea6-9d6d-2fbac0b53192	144022504	4	2026-08-26 09:31:46.025424+00
8250a85f-79fb-4e4b-af1f-e6595306d181	144022504	8	2026-08-26 09:32:03.908219+00
85e0fddf-d0f9-4b4f-be9e-482fef1bc523	144022504	8	2026-08-26 09:32:20.486086+00
4a2190fc-63f1-4e40-a5d0-c9454d3047cb	144022504	11	2026-08-26 09:32:41.085976+00
3067bc1f-d63b-45cc-849d-371efbf3c740	144022504	8	2026-08-26 09:33:00.290156+00
e97fc06e-c577-4aab-8b3f-0fdf90432f24	144022504	14	2026-08-26 09:33:56.300343+00
b344c259-0be0-41e5-bf13-d3377346b357	144022504	3	2026-08-26 09:34:07.486743+00
5af11338-9630-4dcf-952e-15c1dbe22f8d	144022504	18	2026-08-26 09:34:34.902747+00
40149a3d-9ba8-4c5a-9e44-96ba45d97b7d	144022504	1	2026-08-26 09:34:57.438507+00
98f26575-e0a6-4d2d-8d9f-7a9acb749640	144022504	1	2026-08-26 09:48:33.932538+00
6207dc92-d75c-4f49-8008-79f409e9c2b5	144022504	1	2026-08-26 09:48:43.156235+00
126dd963-84e5-4e30-a22c-0ec701f86715	8420420131	3	2026-08-27 09:27:26.495391+00
a7547e7a-1e0a-497d-9d26-4b6e904925ac	229866794	6	2026-09-03 04:25:53.875024+00
266fa0e4-b656-4f24-a621-2ca2704baf1b	229866794	6	2026-09-03 04:26:04.037436+00
71d40a86-8535-4828-a373-8630ba43d56f	229866794	1	2026-09-03 14:29:38.936694+00
f36d0336-5ece-40a3-9530-c1c52951e4e8	229866794	4	2026-09-03 14:29:51.236509+00
8ea34c08-da67-46a4-a39d-7de1f8b57e53	565855709	3	2026-09-11 08:41:24.314723+00
768b6b5f-f885-490f-9fd0-0e9745cc912f	565855709	3	2026-09-11 08:41:24.639336+00
a7f3447b-f4e6-46bf-a15c-ed59fb0ff6e4	565855709	3	2026-09-11 08:41:32.228335+00
26e7194b-26e6-49e0-9477-5c32ddb9b986	565855709	3	2026-09-11 08:41:33.056821+00
beec0261-5ab8-4f90-bca9-ca57af5bf708	565855709	3	2026-09-11 08:41:40.512852+00
aca03738-e0a2-4f95-8edc-e08ed9b25b49	565855709	3	2026-09-11 08:41:40.112968+00
13c6f68e-74ed-4aba-a9b1-638e7d22ccbd	565855709	3	2026-09-11 08:41:48.261123+00
fda2a948-6e8b-4e42-a162-060ea185a2c6	565855709	3	2026-09-11 08:41:48.609267+00
39c62011-f998-456f-b813-c36dd84e5d9e	565855709	3	2026-09-11 08:41:56.128985+00
159fc91d-e863-465d-a4a6-6f69faf4e1f5	565855709	3	2026-09-11 08:41:56.266871+00
d3bc5c0f-9ea2-4dc4-b3a0-0cccb16544fc	565855709	3	2026-09-11 08:42:04.041537+00
2973930e-1c02-4ee5-ad9d-13678f0dc8cb	565855709	3	2026-09-11 08:42:04.459174+00
f821a804-5568-4d41-8f6e-e1fb171cff4a	565855709	3	2026-09-11 08:42:13.571402+00
04068c6b-4dfc-4c3c-9ecd-6dd62805e0d5	565855709	3	2026-09-11 08:42:13.904969+00
04bbe1a3-48b4-442a-b03e-128422199f51	565855709	3	2026-09-11 08:42:33.17643+00
66d29b02-5944-467d-8ccb-69cd094bcb8e	565855709	3	2026-09-11 08:43:08.369433+00
255d8312-5061-4f1a-8ae4-3ef494c8c441	565855709	3	2026-09-11 08:43:24.413059+00
87daaee0-c357-4f19-acac-e3ed987e9f1e	565855709	3	2026-09-11 08:43:48.389441+00
904c7eca-ce76-4342-86c9-bd8539a54d58	565855709	3	2026-09-11 08:44:08.166613+00
6fe4f8cf-779e-470e-b486-b4603397c249	565855709	3	2026-09-11 08:44:36.588293+00
01633411-0c30-4806-b1be-4203f488a5ae	565855709	3	2026-09-11 08:42:33.323331+00
1b8480ba-1ab1-408d-8dda-15344a5d477c	565855709	3	2026-09-11 08:43:36.319652+00
9c3c6e0d-e8e8-4840-85da-92355a0e7e02	565855709	3	2026-09-11 08:43:56.783315+00
88d591e7-907c-4328-a2f8-95920b910c6e	565855709	3	2026-09-11 08:44:16.165059+00
1b18df9b-98c7-4782-b2b0-a2bb23968529	565855709	3	2026-09-11 08:44:28.178105+00
d5d66590-0c9b-497d-8924-802115728696	565855709	3	2026-09-11 08:42:51.710758+00
052b6255-0b90-4d5e-b5f9-cebb97ff8ef6	565855709	3	2026-09-11 08:43:17.374386+00
78ca52e1-53f1-43cc-84c5-063ee4a50884	565855709	3	2026-09-11 08:44:04.40945+00
e3d2cfef-f361-4027-8e37-332effd0236c	565855709	3	2026-09-11 08:44:24.088062+00
b62ac1e3-006c-4f4a-96b9-24c3241cf5c1	565855709	3	2026-09-11 08:44:44.067605+00
83cb6b81-f8b5-46ed-aec7-06398006827a	565855709	3	2026-09-11 08:42:52.046315+00
73e766ea-f810-4dc3-8b66-11525786e252	565855709	3	2026-09-11 08:43:17.619141+00
b38dee95-5d78-404e-a6bf-bb95bb0d18d5	565855709	3	2026-09-11 08:43:56.59053+00
29c4861c-91de-4a8b-8d67-ca32beb6dfc0	565855709	3	2026-09-11 08:44:16.013021+00
55085f8d-e6dd-490b-a191-5ad420324ad0	565855709	3	2026-09-11 08:44:24.252827+00
a761936e-da33-4c7f-8949-315531d45e0c	565855709	3	2026-09-11 08:44:44.275816+00
b75f48d8-e8f4-4cbb-bd29-13770d3ba909	565855709	3	2026-09-11 08:44:56.184915+00
d506f9ad-0f11-44b8-9372-8f73158ef8df	565855709	3	2026-09-11 08:43:09.04933+00
2dc4c0b4-ac2b-4a86-b477-e717e58fd1c3	565855709	3	2026-09-11 08:44:00.295067+00
09a407a1-3761-4b16-b2cc-0b4796baf2b1	565855709	3	2026-09-11 08:44:19.982352+00
9ffdb46d-cb49-4199-a4ca-7716c1f7e8ad	565855709	3	2026-09-11 08:44:40.083966+00
5e85dfff-ab4d-4e3c-865a-af9f3a146927	565855709	3	2026-09-11 08:44:49.380153+00
dbddac77-81cf-4d22-8aa7-b36cfd1c3fdd	565855709	3	2026-09-11 08:43:24.778754+00
82f99da4-bbbf-42b5-8ab4-553e3f2ce6a0	565855709	3	2026-09-11 08:43:40.112324+00
71135027-e652-4a3a-bc5e-12d58982af47	565855709	3	2026-09-11 08:44:00.08264+00
83972775-f040-4a2a-b268-8db16ef9296c	565855709	3	2026-09-11 08:44:29.063764+00
e1b155dc-bad4-4352-9fb6-3de9166da5c2	565855709	3	2026-09-11 08:44:49.037162+00
44da81a2-3ba6-4c4f-8954-6d601f15f5de	565855709	3	2026-09-11 08:45:00.098565+00
ff5e4f94-7a38-4918-a20e-4675537e2641	565855709	3	2026-09-11 08:43:32.113689+00
e3284cab-261f-4de8-9dac-c69fc562a02b	565855709	3	2026-09-11 08:43:32.379982+00
31dee256-93f8-4c43-99eb-bc6dc39f6b92	565855709	3	2026-09-11 08:43:43.994542+00
0cde15bc-b881-42ed-bfea-f88bba032d7e	565855709	3	2026-09-11 08:43:44.359825+00
d7c16289-caa9-4b3c-af09-094821d3f96d	565855709	3	2026-09-11 08:43:52.34008+00
1cd77310-d104-4fe9-ac8a-5c2e4068582f	565855709	3	2026-09-11 08:44:04.182125+00
301b41bc-5922-49f3-aa3f-eae37ebf01b7	565855709	3	2026-09-11 08:44:12.08891+00
0ce46d8c-a83d-4aad-9d1e-481a8267cff3	565855709	3	2026-09-11 08:44:32.755011+00
05f2eca0-1ea1-4d76-ae2a-e77fa7e53c7d	565855709	3	2026-09-11 08:44:40.224943+00
6b5019cc-9db9-4e41-9416-44293f01549d	565855709	3	2026-09-11 08:45:00.263231+00
2d7a9af4-5008-4c85-86a6-20d54987c781	565855709	3	2026-09-11 08:43:36.590755+00
b643b557-04df-41f5-a5d4-b995352d58e7	565855709	3	2026-09-11 08:43:48.199728+00
50b5d894-1e88-4ee9-86f0-1a30c9e4a381	565855709	3	2026-09-11 08:44:07.99571+00
0fb8fdab-e2a2-464a-819e-8a97baa1bec5	565855709	3	2026-09-11 08:44:36.317431+00
e6e19fda-1cb4-47e7-b2ba-ad788877241f	565855709	3	2026-09-11 08:44:56.345104+00
2dcef4bd-781e-4c31-996c-fb077d626ee7	565855709	3	2026-09-11 08:43:52.161405+00
f94a6a7e-6bd1-4e3d-a3b9-53155ff1d4c8	565855709	3	2026-09-11 08:44:11.981033+00
1e737cd5-5773-47d7-93b6-5bbb63491aae	565855709	3	2026-09-11 08:44:20.093209+00
ae8fb9cd-4066-4cb6-981f-bff2b7f43681	565855709	3	2026-09-11 08:44:32.142856+00
d0d0842c-55a3-4443-93f1-4d68c3182bee	565855709	3	2026-09-11 08:44:52.138651+00
79801baf-1926-42fc-8137-1c9d0bb8af4e	565855709	3	2026-09-11 08:45:04.32469+00
06c1356e-81c5-422a-929b-05100849ab9a	565855709	3	2026-09-11 08:45:04.47057+00
0f5b060c-505e-4fca-9c91-2b8fc4c215e2	565855709	3	2026-09-11 08:45:08.055157+00
a5770584-fa28-44b4-8452-ccd1e39887fa	565855709	3	2026-09-11 08:45:08.22831+00
72a44814-da9e-471c-ace4-1ea53f3f3ef7	565855709	3	2026-09-11 08:45:12.035264+00
fedd83d7-ed92-41dd-b326-05aed55b71fa	565855709	3	2026-09-11 08:45:12.231066+00
acfa7f5a-6b85-4083-9232-f15f5bf2787f	565855709	3	2026-09-11 08:45:16.071202+00
c98060f5-80b1-416a-ba89-8f240d366afb	565855709	3	2026-09-11 08:45:16.209391+00
d568a919-5851-4f4a-b9a0-3c3b013d8cf7	565855709	3	2026-09-11 08:45:26.904782+00
e38df93d-b867-496f-9e7c-9eae5afe18ef	565855709	3	2026-09-11 08:45:27.06949+00
fbaa84c9-e696-41fb-b30b-1935c4b9dd95	565855709	3	2026-09-11 08:45:32.347573+00
87876c69-285e-4c88-baa0-c84d19d13533	565855709	3	2026-09-11 08:45:32.557439+00
b666a1a4-da73-4beb-967d-b43b3f303618	565855709	3	2026-09-11 08:45:36.476067+00
817c4826-22c3-4a3d-9110-5fd742f27b5e	565855709	3	2026-09-11 08:45:36.636597+00
f18e37b1-42ed-4385-b04b-f029ed0a45cd	565855709	3	2026-09-11 08:45:40.185758+00
0a32bd99-9e88-457a-9c98-6908918f5817	565855709	3	2026-09-11 08:45:40.344449+00
b1c2c6cf-f353-46fb-afae-03943ee79718	565855709	3	2026-09-11 08:45:44.186703+00
173ce165-6ea1-4fd9-8411-7c95d93dfa7c	565855709	3	2026-09-11 08:45:44.382267+00
1cb5bda4-7ca2-432a-b475-dee3c288ee76	565855709	3	2026-09-11 08:46:48.755685+00
b89890e0-8f5c-4393-acb3-d2cae8e14812	565855709	3	2026-09-11 08:46:49.120798+00
a6d0153b-b82f-4bef-8465-4c093586260a	565855709	3	2026-09-11 08:46:52.650719+00
a965bcbd-2a1e-45de-b6da-5ed0cd819df5	565855709	3	2026-09-11 08:46:52.882244+00
9ddd3988-8ae8-4d32-b631-927e02594967	565855709	3	2026-09-11 08:46:56.640865+00
fe463367-0c9c-441d-b187-420ada71a86a	565855709	3	2026-09-11 08:46:56.823365+00
f6427bee-9120-4426-820f-4a1e5445ae88	565855709	3	2026-09-11 08:47:00.614247+00
e45c5c7c-fed6-46c7-a69d-f39eef509aa1	565855709	3	2026-09-11 08:47:00.78068+00
5e9cfa0b-5ee9-4ee3-af48-3be59a569028	565855709	3	2026-09-11 08:47:04.668012+00
44944064-7e62-4e7e-b4f0-4bfae4c413de	565855709	3	2026-09-11 08:47:08.599496+00
5c7a005b-106f-441b-8983-8ef9829148a5	565855709	3	2026-09-11 08:47:09.074094+00
1a16339c-089d-4c7f-897c-265ec1753fd0	565855709	3	2026-09-11 08:47:12.679814+00
0966e41e-b0d9-416f-a556-355d115daa9d	565855709	3	2026-09-11 08:47:12.795224+00
aa412c9d-1ba9-44de-80be-939882c1491c	565855709	3	2026-09-11 08:47:16.499997+00
e82a3559-b246-44d4-86dc-bb27a0ca7674	565855709	3	2026-09-11 08:47:16.609879+00
eef1a049-7e2b-42e5-87c9-99e4fb2c31c4	134224325	1	2026-09-13 08:24:14.327887+00
9901ba85-221e-4933-8b5e-58a786ede1d6	134224325	2	2026-09-13 08:24:21.225005+00
f7fdd608-ed65-472b-893b-e136f6dd8d48	134224325	9	2026-09-13 08:24:38.855+00
46896940-f22f-4a38-ab8f-319a56b054ae	134224325	2	2026-09-13 08:24:46.749597+00
45393ef0-4041-4440-b6ad-681d1930b804	134224325	13	2026-09-13 08:25:04.473937+00
10949c99-3f7f-45d4-886d-adb08b3657b0	134224325	15	2026-09-13 08:25:23.146918+00
6fde5c01-8a05-4ff3-be8c-fc2b8ca74864	134224325	3	2026-09-13 08:25:30.649057+00
8885c88a-aafd-4fb6-a695-169860b9ba58	134224325	1	2026-09-13 08:26:07.926761+00
a8608454-ac3e-4da3-a8dc-f1225bd64694	134224325	1	2026-09-13 08:26:21.570694+00
c85cc37e-b433-46cc-b128-03574bc0e500	134224325	1	2026-09-13 08:26:26.227791+00
54c6170e-c02f-4f39-8cc1-f271f0bc168d	134224325	1	2026-09-13 08:26:41.251646+00
326c4efa-3cf9-4b9d-a150-7ccd2a700bf8	134224325	1	2026-09-13 08:27:01.66772+00
12271f6a-d7fa-4dab-9afc-3669280a29f4	8420420131	12	2026-10-08 14:55:04.653829+00
ff6f06ae-c099-475d-b678-3e30f216104f	8420420131	1	2026-10-08 14:55:10.079845+00
97ca6a9c-88d1-4e62-a356-050c2a1100a9	8420420131	16	2026-10-08 14:55:36.902683+00
23748159-ae49-45be-938c-944593ccf28c	8420420131	1	2026-10-08 14:55:42.132437+00
1b66b225-66e6-4d08-90f2-a6336b2b4882	468902464	5	2026-11-03 13:48:39.084792+00
\.


--
-- Data for Name: stars_transactions; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.stars_transactions (id, telegram_id, amount, balance_after, source, reason, external_tx_id, related_order_id, created_at) FROM stdin;
9b0516ee-97a8-4517-a631-b2d0f0048f26	311668439	1	1	woodshop	serve	7c411af2-f897-4b3f-8d87-871457f9ec80	\N	2026-07-15 11:54:46.992976+00
0c89f52a-1454-4ed6-b1c6-77c9e06ea59b	311668439	1	2	woodshop	serve	ce560436-e8ca-4e16-9699-8217f5c2072a	\N	2026-07-15 11:54:54.721083+00
56af1b97-059a-430f-9f0d-8bfc0fadd595	311668439	1	3	woodshop	serve	c54e6af0-4f97-4fba-b48e-18dc9757bd7b	\N	2026-07-15 11:55:02.770704+00
24ed16e0-1d8e-4ee2-95eb-d2c553e0d658	311668439	1	4	woodshop	serve	5b502afe-8684-45c8-b8b9-93dba9f76c3f	\N	2026-07-15 11:55:14.947954+00
020b3ae9-590b-441a-ade9-b125636cfc60	311668439	1	5	woodshop	serve	e27f8d95-a850-4c63-a9ad-be6aa4604a33	\N	2026-07-15 11:55:23.117368+00
3acc3519-3b83-47a0-b338-f05886512213	311668439	1	6	woodshop	serve	15850a39-286c-4a5e-a39d-0425362c93db	\N	2026-07-15 11:55:29.352862+00
8dd662c3-1daf-4b40-9776-570a9c56abbf	311668439	1	7	woodshop	serve	142c4c19-5c14-4266-9dad-75065e0a9926	\N	2026-07-15 11:55:35.726163+00
91bc6872-1188-4f1b-9ad3-677518e807a2	311668439	1	8	woodshop	serve	fdefe4a9-69a8-4f99-801b-4c1ae35b9af9	\N	2026-07-15 11:55:50.427028+00
60ceb2de-0d38-4f24-a225-e7ad54edbe65	311668439	1	9	woodshop	serve	dca96bd7-3ced-4233-86ae-26c011edc46d	\N	2026-07-15 11:55:57.992127+00
661be3ea-f046-44e7-92c7-52e3d5dd8ebc	311668439	1	10	woodshop	serve	d40c8418-df3f-4821-a295-d4e14e62be5e	\N	2026-07-15 11:56:06.564793+00
d513c360-7405-4bbe-91d9-64ad3eb2c422	311668439	1	11	woodshop	serve	63a69b29-9d71-4327-aca0-8dce9b2bfa8a	\N	2026-07-15 11:56:13.733111+00
ff03053f-1c88-4996-915f-d84cdbfa5456	8420420131	1	1	woodshop	serve	cb6a7fae-d6db-4880-b9fe-661dbbd24b31	\N	2026-07-15 11:56:14.589042+00
9e5aed3c-a579-4869-b46d-f5c46815072b	311668439	1	12	woodshop	serve	477a0279-ff03-470c-b5cb-f9479d49bc27	\N	2026-07-15 11:56:32.350844+00
08e156f4-0b15-4382-bf1b-7602f1b66dd3	8420420131	1	2	woodshop	serve	4cb677c4-d3e6-4a6c-8b3b-e83c58e3bc3e	\N	2026-07-15 11:56:32.716512+00
e87b79f4-4c8b-4acb-ab04-50e12d0dc1e1	311668439	1	13	woodshop	serve	69102bd4-6953-49cd-8993-5e9c83e1f642	\N	2026-07-15 11:56:36.324444+00
9cb4fa99-ad21-4ee8-a1d0-a7b722cc9bb9	8420420131	1	3	woodshop	serve	83b72ba9-d297-4021-a1c3-c6370aed5349	\N	2026-07-15 11:56:37.401226+00
41c4ca12-3260-4471-b0c8-4200df01a48c	8420420131	1	4	woodshop	serve	79c1b47e-5457-46bb-ad9a-1d6430b84e9f	\N	2026-07-15 11:56:44.29213+00
28b6c1d4-8c60-4698-8e16-3e6a356033a8	8420420131	1	5	woodshop	serve	de7333c1-cf27-43bf-adf3-04a8295df94b	\N	2026-07-15 11:56:48.079794+00
b2dcd7b8-29c7-46d2-a650-ad2417838003	311668439	1	14	woodshop	serve	d4f908a8-b459-48d6-8610-d39d08021249	\N	2026-07-15 11:57:20.929404+00
85c68877-dad2-4e4a-8a97-63488abf8b9f	8420420131	3	8	woodshop	harvest	3e2535f9-74ee-4972-b688-f33ead297fa2	\N	2026-07-15 11:57:25.006785+00
1244e232-d3d2-4cfb-a372-b66dd94326e4	8420420131	3	11	woodshop	harvest	767dd18d-ef43-4bb3-8013-c2e28a242001	\N	2026-07-15 11:57:25.635618+00
43aea399-6d7c-4886-821b-9f65c33a2ad1	311668439	1	15	woodshop	serve	394cd133-77c1-4acf-ba7f-3880f0ebb536	\N	2026-07-15 11:57:26.873812+00
0349348d-0939-4f3e-97c3-fc3c99da67cc	8420420131	-10	1	plot	purchase	\N	29d8095b-036e-44c3-bb52-e6e5564ec3ab	2026-07-15 12:00:23.280639+00
bb298f10-700f-4ae3-a794-e6c1cbe04922	8420420131	3	4	woodshop	harvest	52c15e00-9ee3-49a2-ba60-934614a33c2c	\N	2026-07-15 12:25:52.9137+00
cd2b2a1c-9d8e-4238-a4f0-3d8167586290	8420420131	3	7	woodshop	harvest	dc96482a-850c-4823-a4eb-269f04c451cc	\N	2026-07-15 12:25:55.667664+00
30bc3776-a723-4738-a522-c4871f9fcbdc	8420420131	3	10	woodshop	harvest	22f9a587-5e5e-4a5b-abb5-3e554a4f8530	\N	2026-07-15 12:25:56.165038+00
3493807d-15b6-4430-8d7d-efa544593fe4	8420420131	3	13	woodshop	harvest	b66ff04d-a4d9-4657-a47b-292dbb1377d7	\N	2026-07-15 12:25:56.477113+00
33b9b9ea-bab5-4f42-a0c7-8ea08adb4416	8420420131	1	14	woodshop	serve	93c31e28-bed9-4bb4-a446-5acdbcfaf3d7	\N	2026-07-15 12:26:24.677022+00
41d335b0-f9f3-4780-a7c5-d7b53c53bc61	8420420131	1	15	woodshop	serve	5c21818a-3889-4e3e-a580-2d563ee5c3d0	\N	2026-07-15 12:26:29.643199+00
6fb4a0c5-c010-403c-92b3-05cbc6d31535	8420420131	1	16	woodshop	serve	372f1679-b1f7-4676-aa6d-f5fdc3ce7e88	\N	2026-07-15 12:27:18.268444+00
0935cae3-d0b2-4c52-8aa1-3ae93a082fa2	8420420131	1	17	woodshop	serve	81a8466a-de98-4474-8e48-98a8d1603514	\N	2026-07-15 12:27:25.051509+00
80077eb5-73ed-4dc2-8a28-816d5b787b83	8420420131	1	18	woodshop	serve	cb22fc36-824c-408c-b648-98bd005084e4	\N	2026-07-15 12:27:51.765911+00
2f72395b-5c24-4841-8baa-e8c84d75c383	8420420131	1	19	woodshop	serve	b8073a9b-ac0c-428f-81da-0c1f74c59f40	\N	2026-07-15 12:28:05.395437+00
a9aad8f0-9d60-4f43-b673-415ff99c0547	8420420131	1	20	woodshop	serve	2c6c90da-324a-446e-8c02-6a4939885093	\N	2026-07-15 12:28:12.014518+00
6466e7d7-7f93-4acf-aa26-8acd9bb7e85b	8420420131	1	21	woodshop	serve	d09f5b2f-f0e1-4998-8577-72932bcc6a7a	\N	2026-07-15 12:28:18.993835+00
ddacc747-5bd4-4ac3-97c4-170596162825	8420420131	1	22	woodshop	serve	1c590267-fe00-42d9-ac6f-133c27a5a0f4	\N	2026-07-15 12:28:25.3969+00
e117f703-c8f9-4d25-89bd-6744f8b223a5	8420420131	1	23	woodshop	serve	c758938e-4382-4085-b47a-d8f96854d9c9	\N	2026-07-15 12:28:32.749278+00
456ed94f-9ad3-4b95-a1a1-9ddb12960dce	8420420131	1	24	woodshop	serve	c969ec63-66b3-4c76-b37d-3790f44b61b6	\N	2026-07-15 12:29:01.779621+00
f0a4d6c7-21ad-4b2a-8720-8e607411faee	8420420131	1	25	woodshop	serve	c1bb97bb-03a9-44eb-b729-ce88414e58a4	\N	2026-07-16 07:25:04.209033+00
0f4b343f-013a-41c4-ab9a-7a7c49bbb00d	8420420131	1	26	woodshop	serve	1d5619ee-c053-4ffe-a6e5-f606f3ad75f1	\N	2026-07-16 07:25:09.173296+00
adb72ea1-a77c-4167-afe1-3757902b06b3	8420420131	1	27	woodshop	serve	c9b11904-1685-4c1f-89f8-e3241c1da088	\N	2026-07-16 07:25:25.729776+00
7506824c-6813-401f-926c-67ef8c26d5d9	8420420131	1	28	woodshop	serve	77b55884-a84a-41e3-860c-06e56c149e7f	\N	2026-07-16 07:25:32.887841+00
67ffb4d0-bd10-42a9-b424-14cced98aa0e	8420420131	1	29	woodshop	serve	cba7113f-1178-47ec-8d33-5b6623ff434e	\N	2026-07-16 07:25:37.340118+00
e8736d70-f1c1-41e9-b9cf-ff3557ba10ba	8420420131	3	32	woodshop	harvest	ba7484cb-5377-4f26-a007-e1e5e1d26cc7	\N	2026-07-16 07:25:50.046706+00
c62feb44-9c53-485b-bd4a-d03be117e625	8420420131	3	35	woodshop	harvest	4547b255-27f6-4c43-bdd6-1a55a5ae1cff	\N	2026-07-16 07:25:55.088038+00
75982eeb-f7e5-442c-b616-f04c0abae981	8420420131	3	38	woodshop	harvest	5116c05c-c155-42bc-aea7-59eab08f4d76	\N	2026-07-16 07:25:56.13703+00
004a0356-802e-4c16-a033-157b4020ccfd	8420420131	3	41	woodshop	harvest	9e0bcfac-de4f-495c-b1f2-7efa7789301d	\N	2026-07-16 07:26:01.326753+00
5d325a6f-53c4-4540-9233-e2c87cc42c43	8420420131	3	44	woodshop	harvest	b57dd131-4a4d-496a-8882-aafa70392f4a	\N	2026-07-16 07:26:01.806447+00
82609fe5-7e39-49ca-a6d3-52cba6c0241a	8420420131	3	47	woodshop	harvest	dafcef2e-71b9-4bbd-a0e1-2d53eb5d8f79	\N	2026-07-16 07:26:04.055892+00
6daf8382-0bae-4e13-8f89-3995b798827b	8420420131	-47	0	plot	purchase	\N	8d253107-0f3a-4af4-8e0e-cb3ea66f506f	2026-08-09 13:18:28.301116+00
92b5f83f-64f1-4b25-bfa1-c93bb0731b6d	144022504	2	2	skate	run_complete	e740f87e-7957-4c6d-b0c9-a440d57fb927	\N	2026-08-12 07:49:09.663651+00
7463128d-b602-47f7-af77-20ac9d31ecc2	8420420131	1	1	skate	run_complete	3d972146-370c-474e-a995-36a6522b75bb	\N	2026-08-12 08:48:19.240427+00
fcd6a403-db1f-4694-8aa0-d02793bcf2ec	8420420131	2	3	skate	run_complete	daaa3c42-f2a6-4df8-b69d-09c6a7666bda	\N	2026-08-12 08:49:04.856879+00
3f67b381-1fc7-497e-bf73-372692b97f1c	8420420131	6	9	skate	run_complete	7a1a133d-e853-4e80-bab9-41cd15028a22	\N	2026-08-12 08:49:20.168258+00
dc7e3ee5-7587-4d10-bd3e-a56847817f98	8420420131	21	30	skate	run_complete	d5e87fe1-7c9d-427e-94a9-43320a73b0ab	\N	2026-08-12 08:49:49.968833+00
b3ac8ea8-2880-4fb4-9ae4-a4b12a419ba7	8420420131	12	42	skate	run_complete	00f44f4d-3aac-4c62-a456-967fa6ac879e	\N	2026-08-12 09:38:53.103727+00
1fce8145-9dc7-4a63-861a-d66760a8f21a	229866794	8	8	skate	run_complete	535a5e06-5a1b-4099-b104-b3adeedd88fa	\N	2026-08-12 09:44:08.140768+00
af40e2e9-cac5-4440-84ce-f399291444e8	8420420131	1	43	skate	run_complete	0d1460d6-0228-47a0-91e8-1863b44392e4	\N	2026-08-12 09:49:35.650757+00
1646095c-21c6-4625-9b58-8b2ae9c66422	8420420131	15	58	skate	run_complete	7d1259de-6767-441c-b972-d30c9bfabfdc	\N	2026-08-12 09:49:55.835778+00
0dcf13a0-8c4e-46c5-abda-76b211eebecc	8420420131	4	62	skate	run_complete	d3a1f3d3-2ee4-4068-938b-155f37979fd2	\N	2026-08-12 14:51:56.765573+00
bec81e56-b454-49ba-a485-ab3c391232af	144022504	9	11	skate	run_complete	7f375a77-5aee-4bd7-8f07-5519f57382cc	\N	2026-08-12 15:55:19.172832+00
fa6bfeaf-b725-47a4-84c0-6fbb6cca50bb	144022504	4	15	skate	run_complete	7c3d13df-03b8-436f-b9e5-8b3caeedc6c3	\N	2026-08-12 15:55:28.495133+00
de0f8b04-6a75-453b-8472-f4764bcf78dc	144022504	1	16	skate	run_complete	9528eb37-1801-4b17-841c-857cd87e8a4b	\N	2026-08-12 15:55:36.994569+00
5c6b2c4f-8c0e-4c53-8cc3-0f95f62e03be	8420420131	6	68	skate	run_complete	3e64d55d-d5b0-4a7c-b5e0-7b4523e151a5	\N	2026-08-12 17:04:06.708952+00
b67f7851-9379-47cf-aad0-6b611022cbc7	8420420131	8	76	skate	run_complete	bd9baedf-e7b5-4400-bea7-f43ebe80e9ca	\N	2026-08-12 17:04:22.938883+00
e0088ba1-66b8-4bfe-a69d-0acd1d1a0955	8420420131	1	77	skate	run_complete	60549eff-45c6-426a-bef3-f947a62729ff	\N	2026-08-12 17:04:25.777021+00
9ffba868-f13b-4d64-96c1-22a025cd0785	8420420131	17	94	skate	run_complete	7835f867-606d-477d-b9aa-096cf167a107	\N	2026-08-12 17:04:48.784937+00
97ee2115-f8f1-4070-aecb-387d5e6a9591	8420420131	16	110	skate	run_complete	5e9bc0c7-8735-4686-b046-3f789d265a6c	\N	2026-08-12 17:05:08.979598+00
a78defaf-d392-4860-81c6-e354839e503b	8420420131	8	118	skate	run_complete	2ae9faff-98ca-4b76-8605-a4cb69289388	\N	2026-08-12 17:05:22.297825+00
bf39d71b-9719-4049-ba52-11b1115ed6da	8420420131	18	136	skate	run_complete	bf57f97d-ae75-4a8f-a663-e00bd891c8e0	\N	2026-08-12 17:05:43.149451+00
fc6716ad-3e40-4873-a729-7d8b4c69d1f9	8420420131	15	151	skate	run_complete	ad8adeea-37ee-44a7-b722-20da00d39f45	\N	2026-08-12 17:06:04.984847+00
80450971-8de4-4199-9763-d7b046d85a46	8420420131	2	153	skate	run_complete	44a99735-c918-48c0-a56a-7a792d85c2b4	\N	2026-08-12 17:06:11.027749+00
95db891f-51b5-4eed-85c9-5d7221ba5810	8420420131	12	165	skate	run_complete	5607c9dc-6d04-43ad-82e2-1f20ccf9aaa1	\N	2026-08-12 17:06:30.387418+00
3e0fec34-8cbb-41d3-90e3-451964544675	8420420131	22	187	skate	run_complete	aed03416-8737-47c1-9e49-d15a9d7475e1	\N	2026-08-12 17:07:03.940188+00
a88c1959-221b-4544-9dd0-502c51dfbabf	8420420131	-47	140	plot	purchase	\N	bb1b5cce-e9a2-4a3b-b1b7-3fcc9b0a9f6f	2026-08-14 13:17:47.64605+00
a537830b-9f15-4421-b363-4ec2c584d5c9	250330133	2	2	skate	run_complete	cb81118a-ca51-46c4-a672-7e4fc81f392f	\N	2026-08-18 15:12:21.043199+00
db225baa-6aff-403a-8d8c-e4b5b165c256	8420420131	1	141	woodshop	serve	2ab367a4-1b43-4862-96ec-1238ab604765	\N	2026-08-19 12:08:32.544008+00
3b03cea1-f237-4b05-bcb7-c250a18d2409	8420420131	3	144	woodshop	harvest	3276df17-b05d-45a2-8824-bf4d3bbc748d	\N	2026-08-19 12:08:35.387411+00
9b6686bf-4505-4506-b4a1-ea4bafeb24a2	8420420131	3	147	woodshop	harvest	69bdbd46-42a7-480b-9c4e-ad0a3e866611	\N	2026-08-19 12:08:35.823735+00
88416f05-f3b1-492f-ba13-37109532c9ce	565855709	11	11	skate	run_complete	afa5facb-0430-47c5-850f-ccd24503172b	\N	2026-08-20 01:42:26.22559+00
4b3ca9dc-e90c-4753-a70c-3825c21ad0fb	565855709	11	22	skate	run_complete	4e002751-5158-4648-ae0d-2fecae25e6c7	\N	2026-08-20 01:42:42.696852+00
eeb89dc1-df3c-4a78-a301-54593c7f184c	565855709	1	23	woodshop	serve	7eb972d2-24e2-4a1b-b2e6-51d1a3c88740	\N	2026-08-20 01:43:33.30486+00
1ae877ff-c30a-44df-8839-bb8481f71058	565855709	1	24	woodshop	serve	c264f55e-b90a-4855-a444-f25cafee7f19	\N	2026-08-20 01:43:38.939405+00
998f1db4-3206-432a-a6fe-b920900f5cae	229866794	3	11	skate	run_complete	2e9634de-25bf-4a57-8b30-0983c2917dd3	\N	2026-08-20 09:43:07.869781+00
f3454cd5-76f7-4f3b-afea-cfbea5d96118	8420420131	7	154	skate	run_complete	88e21d61-f347-4450-b6d5-e8d2f8f70769	\N	2026-08-25 17:22:00.354866+00
37c913d6-5755-42f0-ac40-d47d9dd12485	8420420131	9	163	skate	run_complete	3747680a-d9df-4e74-b20d-fc75da516622	\N	2026-08-25 17:22:16.429153+00
781d85a0-91b1-47c5-9c55-0d31d0cf05f8	8420420131	14	177	skate	run_complete	00b835aa-45fd-436e-bf13-7d0153d987cf	\N	2026-08-25 17:22:34.902051+00
68fc52c9-2434-42ec-aeae-9bf724e6126e	8420420131	3	180	skate	run_complete	0701adfb-5a56-4052-9440-3d1e4d066676	\N	2026-08-25 17:22:44.178878+00
df2d9299-e007-4a0e-860b-b34802002340	8420420131	26	206	skate	run_complete	1dfb83eb-113d-4080-8a04-8c07cffce161	\N	2026-08-25 17:23:13.983644+00
2e79e966-62e1-460b-8d3e-4fd7eccd4cfe	8420420131	20	226	skate	run_complete	693e60d9-8260-4116-b349-ac44bd00151e	\N	2026-08-25 17:23:37.123334+00
5ed82077-a894-47c8-824b-82b1183d7776	8420420131	3	229	woodshop	harvest	d36fded4-c403-41c1-8c34-5e7b16eafe85	\N	2026-08-25 17:23:46.704205+00
52da3cfb-1b7d-4bfa-8c66-c7cad4c58415	8420420131	3	232	woodshop	harvest	4b96568a-c019-4b3f-9b9b-b61db616734f	\N	2026-08-25 17:23:48.136488+00
7cfcf448-3a40-440e-84eb-ce96808c946b	8420420131	3	235	woodshop	harvest	01450916-e360-4d33-921e-129d48f0bca5	\N	2026-08-25 17:23:55.290678+00
736beaa4-637f-4254-9844-c234e532b0d5	8420420131	3	238	woodshop	harvest	de37405c-362e-47e0-ad32-221b6ea8f90c	\N	2026-08-25 17:23:54.800632+00
d3fc4df9-9377-4447-adc1-a2f124d01017	8420420131	3	241	woodshop	harvest	6c3c85af-da8e-4043-9b8c-c58b772cb30f	\N	2026-08-25 17:24:08.688132+00
e729549a-bc61-4641-a603-2008c29fd91f	8420420131	3	244	woodshop	harvest	fa5f89fa-743e-4153-835b-50daf7926f1d	\N	2026-08-25 17:24:08.072399+00
ef2d8678-f5cd-402d-9356-387a6f6ce4c1	8420420131	3	247	woodshop	harvest	db627262-15c9-4805-b294-123fe1babce9	\N	2026-08-25 17:24:26.982001+00
af1a2928-d893-47a4-8cc0-1b378f58a979	8420420131	3	250	woodshop	harvest	208ce982-89d0-4d22-8615-c3fd293f4f40	\N	2026-08-25 17:24:27.848124+00
ea789570-d851-4508-99cd-bca0c7f74624	8420420131	3	253	woodshop	harvest	4a557718-d41f-4ea9-872c-c27f7b5da310	\N	2026-08-25 17:24:26.428604+00
1da4eb3f-d098-4d9b-848a-3ec845b63856	8420420131	3	256	woodshop	harvest	66136a19-806e-45c1-85a0-67a44eb29efc	\N	2026-08-25 17:24:27.450235+00
fac0b0e5-c0c1-4303-a7bb-aa079a32db54	8420420131	3	268	woodshop	harvest	b07d8628-f985-45a6-b6df-6ff62020f11c	\N	2026-08-25 17:24:37.623687+00
4e9a1804-1b1f-4b59-817e-84e242bb643c	8420420131	3	283	woodshop	harvest	ce66fe78-55f7-40ad-839d-f843f3b9e858	\N	2026-08-25 17:24:52.579779+00
ca3562f5-bf8d-4d17-8894-3cc567552339	8420420131	3	292	woodshop	harvest	7ae1f26e-c3ef-4c91-9f78-568e6ae15d41	\N	2026-08-25 17:24:55.665846+00
77573165-afea-4371-bb9e-5fd20aeee18c	8420420131	3	298	woodshop	harvest	dbf9e841-1c66-412b-ba34-5b6cc2a33616	\N	2026-08-25 17:25:02.843856+00
e69ae162-76c6-4bcb-a18a-d2bd181ee6e1	8420420131	3	325	woodshop	harvest	89898a19-d77f-420b-a615-03739914e2d1	\N	2026-08-25 17:25:20.020072+00
98e90c3b-a571-4aff-925b-01440904266a	8420420131	3	331	woodshop	harvest	2024213c-48b5-4688-8364-f7cd368f2916	\N	2026-08-25 17:25:26.867956+00
48a13dbe-5dea-4397-9890-38a1f5d4db83	8420420131	3	259	woodshop	harvest	1fe650e0-6b6e-4ae6-be55-24545d4f9585	\N	2026-08-25 17:24:35.031166+00
5e6c336e-b3a4-425e-862a-9b034321b0e9	8420420131	3	289	woodshop	harvest	39469000-7125-436d-9d26-2096fc768962	\N	2026-08-25 17:24:55.201007+00
d1f354f3-d3b8-4708-81fd-404b60c8d3c8	8420420131	3	304	woodshop	harvest	e0574b22-f19d-40ee-b8a4-22df9becf899	\N	2026-08-25 17:25:03.826573+00
7e710afb-5b25-4b44-b913-35c4c47fa0ac	8420420131	3	319	woodshop	harvest	6de1623b-871a-4a6a-b59c-71e442d2df0f	\N	2026-08-25 17:25:16.709424+00
8e06a25b-7064-4251-ba53-8bbfe5e4a7b9	8420420131	3	334	woodshop	harvest	400e9040-766d-4eb9-9480-1e87df950e69	\N	2026-08-25 17:25:27.364617+00
1b05e754-91e0-4eec-9b83-53976e713802	8420420131	3	262	woodshop	harvest	90180f9c-04d9-4d87-ab33-40d9e133ff36	\N	2026-08-25 17:24:35.412613+00
0e5a2093-d94d-4dc4-9521-1cbb4e657207	8420420131	3	265	woodshop	harvest	0d0a580b-f815-4498-bc83-44505f8c883e	\N	2026-08-25 17:24:35.909141+00
8c25f8a7-565c-446f-9126-59e405b442e1	8420420131	3	280	woodshop	harvest	6f71a640-64e9-49a4-9161-0e2b096f2f28	\N	2026-08-25 17:24:52.09611+00
d14d9369-1b08-47b4-a02d-c63b5c2c76f7	8420420131	3	295	woodshop	harvest	c6627158-4dbc-48ab-bb29-f36fd7551bf3	\N	2026-08-25 17:24:56.14153+00
54b2ea73-e4a9-4431-a6a0-c36f1bf6166b	8420420131	3	307	woodshop	harvest	fb5bbfd2-6bd9-4446-ae4a-dd30a37e6b75	\N	2026-08-25 17:25:07.070278+00
87c9cd46-f5aa-4d67-90b0-775680141e9b	8420420131	3	271	woodshop	harvest	6784ddfa-1d7a-46cf-9baa-3369a56c8ffc	\N	2026-08-25 17:24:43.030927+00
ffb346ab-8ad1-4c26-807e-dad56047f099	8420420131	3	286	woodshop	harvest	0bd540af-cd2e-4dcc-b1bd-fe2d4acb79cd	\N	2026-08-25 17:24:54.792409+00
ff82a120-4570-4f97-b8bf-b4f0916607d4	8420420131	3	313	woodshop	harvest	f50a2c66-9f87-4aa3-9204-866528fab453	\N	2026-08-25 17:25:11.840379+00
cd973524-9ad8-49c9-93f1-c942aec88433	8420420131	3	328	woodshop	harvest	50df5e91-ed4b-4be0-a501-5a1e83d32d32	\N	2026-08-25 17:25:23.050498+00
f1fa237d-0f42-43b3-aba5-272c651e2bd4	8420420131	3	274	woodshop	harvest	83a9bed7-da5b-4821-b635-b22ac17bffc8	\N	2026-08-25 17:24:43.288965+00
f078c402-5540-4c26-b753-976eb840ceeb	8420420131	3	310	woodshop	harvest	cd088a1c-0a15-4a5d-84d6-9441c51712b0	\N	2026-08-25 17:25:10.961437+00
6be13181-133f-4a05-b307-ee143f108ae5	8420420131	3	277	woodshop	harvest	436c1858-76e5-4624-9e7a-0dfe381d9618	\N	2026-08-25 17:24:51.130745+00
1e4147d7-a9f5-4c99-b879-e8a06b2c4b73	8420420131	3	301	woodshop	harvest	b8736e4c-6846-42aa-a4d4-6b91f25b7337	\N	2026-08-25 17:25:03.273259+00
fecf41d6-7ef6-43be-9f98-d370d8fe503f	8420420131	3	316	woodshop	harvest	ec24fb1d-76bf-4230-84ef-7d2c6cb69829	\N	2026-08-25 17:25:12.763851+00
a5ebaa94-7c7a-4343-b96d-31e061a6f112	8420420131	3	322	woodshop	harvest	fce9eb4e-186a-4cf3-b4f2-a2ab56d27837	\N	2026-08-25 17:25:18.955611+00
6e1b29e8-ba1e-48c1-b30c-4f411327c091	8420420131	3	337	woodshop	harvest	5ad6b108-4f29-4e5e-b1eb-4074e168a9a4	\N	2026-08-25 17:25:30.910843+00
52b16270-8e24-4535-8f4c-55e2593e83c3	8420420131	3	340	woodshop	harvest	56e0091c-5324-45b3-bedc-dd0de3f40807	\N	2026-08-25 17:25:31.378012+00
af99366e-9e9d-4f79-9ef3-7c134f4e41ee	8420420131	3	343	woodshop	harvest	201f8153-982c-471f-8311-f01d0aa35eb3	\N	2026-08-25 17:25:31.87077+00
06c3144a-a566-4104-ad85-ffc21d97803e	8420420131	3	346	woodshop	harvest	ac3eda1b-46c6-40c2-b71a-28a730fd14be	\N	2026-08-25 17:25:34.961234+00
3f44aa09-3411-4431-8f33-4150cc0394ab	8420420131	3	349	woodshop	harvest	51571471-26ee-4dc5-836f-36ac38349744	\N	2026-08-25 17:25:35.465089+00
9691352f-8eeb-4ee5-ae59-70683a8aafe8	8420420131	3	352	woodshop	harvest	79a891c5-66b3-4fc3-a3fe-45fd3c63e361	\N	2026-08-25 17:25:39.028039+00
6b6bdc44-f4f0-42b9-86e8-5141947c5b5a	8420420131	3	355	woodshop	harvest	431d1ff6-73ec-40ac-8946-1b4f71bf737f	\N	2026-08-25 17:25:39.479899+00
04b4ca42-2459-45f5-bcbd-70c598c22164	8420420131	3	358	woodshop	harvest	96764566-28c6-4381-8722-412b7cee49f6	\N	2026-08-25 17:25:43.074372+00
39c015ea-c0ac-44d9-b5df-a798bfb4c0fd	8420420131	3	361	woodshop	harvest	e14368dd-f03a-400a-b663-b7115b0620ed	\N	2026-08-25 17:25:44.095675+00
5ce96136-4360-43cf-a1fe-0146ce522d5f	8420420131	3	364	woodshop	harvest	676f31e3-d363-4bf9-9dd2-f3bc66170bb9	\N	2026-08-25 17:25:47.091383+00
363d5bfb-a9a4-43c9-8091-a9522fcdd5ed	8420420131	3	367	woodshop	harvest	775e10f3-865e-432a-b798-faf4ac21f3c1	\N	2026-08-25 17:25:47.766493+00
daecf749-9128-4f9c-8d79-28371c280af8	8420420131	3	370	woodshop	harvest	5f9c88f4-69cf-4a6e-b2ab-755a495dc342	\N	2026-08-25 17:25:51.108445+00
481cf32c-8f02-40fc-b450-f444831bbc90	8420420131	3	373	woodshop	harvest	d601ff58-9717-48b7-aa94-4e8455e1cf79	\N	2026-08-25 17:25:51.595059+00
40220ebc-4d31-4271-9e1e-07a37e623e88	8420420131	3	376	woodshop	harvest	3958159b-e532-4546-83ad-0bf26b354a41	\N	2026-08-25 17:25:54.985433+00
b6ba27ef-2387-4a3e-9d82-d973c9fca018	8420420131	3	379	woodshop	harvest	4688027b-a43a-464a-80c9-ddffd2286aec	\N	2026-08-25 17:25:55.505286+00
8bc5c64c-90a5-4fd4-a941-4188b3af3e22	8420420131	3	382	woodshop	harvest	5efb4d58-85b6-4713-bd40-39b16c4930f0	\N	2026-08-25 17:25:59.124991+00
896c14e2-c5a3-4a4f-804a-1e4c4fe3bf27	8420420131	3	385	woodshop	harvest	113af0f3-dd3a-4934-a997-3a227a1dd0c2	\N	2026-08-25 17:26:03.313384+00
89e640e8-ce44-44c4-867a-ea4ffc91b0e8	8420420131	3	388	woodshop	harvest	1306235b-c47f-4074-bd54-4bfbbc78c8e4	\N	2026-08-25 17:26:03.943795+00
0c9ea404-9b42-4f51-bb8a-ec9a43859cfa	8420420131	3	391	woodshop	harvest	291d6941-46ea-4c65-9632-11eb328f02f5	\N	2026-08-25 17:26:04.540909+00
07ddecc1-fabd-4508-bd20-f4c1313e89be	8420420131	3	394	woodshop	harvest	561a3ecb-306e-4ab6-9cd4-f01022b006e7	\N	2026-08-25 17:26:07.130768+00
452fc49d-28cd-4f28-a4ab-a1c63d6b974d	8420420131	3	397	woodshop	harvest	fbd9f5b0-3524-42f7-a15c-e83aabd57487	\N	2026-08-25 17:26:11.066299+00
4bc0f815-a72f-45c9-8463-f66b418eb284	8420420131	3	400	woodshop	harvest	60723aa4-43e5-4776-a3c7-30b42bbba778	\N	2026-08-25 17:26:12.035023+00
46fc22d6-c16e-492e-bb83-b3eeeac4a532	8420420131	3	403	woodshop	harvest	bd68e43d-8a82-483b-9e1d-97858539874f	\N	2026-08-25 17:26:11.555394+00
05966cea-8cd8-4910-815d-ca279dd4c28f	8420420131	3	406	woodshop	harvest	bdac9bb3-205a-4dbc-9ee3-ab2f441c8e09	\N	2026-08-25 17:26:18.432725+00
18cd9cf5-0404-4ee9-bfb0-3719b9e10185	8420420131	3	409	woodshop	harvest	8ca14192-4b1b-445e-a0c7-ee5fe91a626e	\N	2026-08-25 17:26:23.462208+00
13b005d2-40be-4002-b298-154eecffdfda	8420420131	3	412	woodshop	harvest	639b0c5c-d4e0-4263-8a3e-9b2ec3ad44ee	\N	2026-08-25 17:26:24.03547+00
f9f547ab-26cc-495b-a4db-dc94c6cc6b52	8420420131	3	415	woodshop	harvest	12192d70-a07e-4302-b135-9cb98814087e	\N	2026-08-25 17:26:27.366472+00
5eaafce0-af33-49aa-b0c2-03abf5ff4a82	8420420131	3	418	woodshop	harvest	4791c188-b511-4923-ab2f-78c4b8afedd3	\N	2026-08-25 17:26:28.196235+00
fba6ddcb-cff6-430b-9ae2-01292173ca98	8420420131	3	421	woodshop	harvest	600cf75e-9cac-4bf3-9c6c-430b19348452	\N	2026-08-25 17:26:31.191332+00
fa1b731b-9c16-4c8c-9836-08ef63a7b81d	8420420131	3	424	woodshop	harvest	458771a6-567b-420d-a7a0-79148179456a	\N	2026-08-25 17:26:35.023795+00
f5b2fa6b-6b80-47b9-a1c0-721d1f595bb8	8420420131	3	427	woodshop	harvest	9def1c30-72d7-4edb-b3d5-1b72d56b654c	\N	2026-08-25 17:26:35.823903+00
19b3cad4-2be8-4fcf-bea8-e9d064f90bbf	8420420131	3	430	woodshop	harvest	3641cb7e-597a-4aa0-9ccb-0afec47742c5	\N	2026-08-25 17:26:36.574337+00
0921e1a9-c24f-4681-83a2-96c09d69fcae	8420420131	3	433	woodshop	harvest	2bf38915-cae8-4777-ada5-fe36617a8c21	\N	2026-08-25 17:26:40.146084+00
1fc1ba26-d22c-48a8-b384-8992821a5c10	8420420131	3	436	woodshop	harvest	7accda33-7435-450b-b072-793ac15daa9d	\N	2026-08-25 17:26:43.002952+00
c01c98e7-21e9-43f5-ba15-4db8bb282649	8420420131	3	439	woodshop	harvest	b297e677-ec48-44df-88d2-f5fbfaa1eed3	\N	2026-08-25 17:26:43.991382+00
b577860d-215b-4e1d-bdba-df4585107e9d	8420420131	3	442	woodshop	harvest	21dcc67f-faeb-45cf-8c94-f736c3927acf	\N	2026-08-25 17:26:43.510968+00
720cbb50-5e7f-4d09-8afa-adbfbe6787f4	8420420131	3	445	woodshop	harvest	5c521867-97b7-4b3e-8b46-2b034243b1fb	\N	2026-08-25 17:26:48.808517+00
30a7dae8-e19e-461c-8459-464e2dfeadbf	8420420131	3	448	woodshop	harvest	bd15b89d-1092-4647-8a70-09f6ab380f4f	\N	2026-08-25 17:26:51.012309+00
537f18a6-63a0-4261-ac02-f72fa77a7792	8420420131	3	451	woodshop	harvest	d8187d66-7ff5-435f-98ae-2a457446ebda	\N	2026-08-25 17:26:51.665814+00
901716b9-3f7d-487b-ae6d-34049094c797	8420420131	3	454	woodshop	harvest	c46b64b8-5008-4342-9708-127ed4c73c60	\N	2026-08-25 17:26:52.264492+00
cc6a4084-b8e8-4950-9306-451bacc04fdb	8420420131	3	457	woodshop	harvest	21fe42c5-cfc6-4e60-9160-cfbe622242da	\N	2026-08-25 17:26:55.144905+00
c7a769aa-9499-463a-9973-6cd964386952	8420420131	3	460	woodshop	harvest	fc285e08-a7c7-42d9-b6d1-81a5bff0c9cb	\N	2026-08-25 17:26:58.988113+00
1f632cb8-9d83-4e9b-9f8b-bea273963000	8420420131	3	463	woodshop	harvest	68eca690-fcfa-4032-a007-330da6d7932e	\N	2026-08-25 17:26:59.651804+00
88da1136-1677-4ad9-8328-4ec085d5e0ef	8420420131	3	466	woodshop	harvest	c702c9a2-8446-492c-aa05-eba4f1886975	\N	2026-08-25 17:27:00.129098+00
8961e29d-3bb4-4f36-9be6-62ea7fe6f7d5	8420420131	3	469	woodshop	harvest	21cf5490-fead-4e75-acee-e0e91913105b	\N	2026-08-25 17:27:04.204645+00
d8ee0ce7-4be2-4ae0-8f1d-ae4f64337bf6	8420420131	3	472	woodshop	harvest	0dd44e0a-e86f-47fb-950c-5b0a531985b7	\N	2026-08-25 17:27:07.227781+00
663e65a9-35ed-4571-b7a1-20b0a48adabd	8420420131	3	475	woodshop	harvest	98ba04b1-a3e2-4159-908e-39485259b9a1	\N	2026-08-25 17:27:11.090453+00
420bd11e-03b0-40da-b64d-4197b0857ee3	8420420131	3	499	woodshop	harvest	b189da2e-e276-41d5-b8fc-71fe923223b3	\N	2026-08-25 17:28:03.3741+00
a6b5e85e-8c41-42bf-a6d4-e269c230ab50	8420420131	3	478	woodshop	harvest	2bd5ba4c-0f56-4aca-9795-c4b571329f7a	\N	2026-08-25 17:27:11.571484+00
13d6711b-c3ae-4ffa-9d29-6ab386775976	8420420131	3	490	woodshop	harvest	094671ec-30e8-4bb0-9d73-6e3a331a0345	\N	2026-08-25 17:27:56.391566+00
54ea9037-e970-4beb-a122-35eee67ef00c	8420420131	3	505	woodshop	harvest	d23029ca-e8d2-46d9-b48f-feada2c7d739	\N	2026-08-25 17:28:07.188378+00
f2d2ee9b-cca7-424c-88bb-adf455b831a4	8420420131	3	481	woodshop	harvest	1e77ef98-e74d-4292-949a-e192dee86792	\N	2026-08-25 17:27:15.124435+00
46912be6-bf02-415f-ba36-3d3de588d60d	8420420131	3	502	woodshop	harvest	92c9a160-7b29-407a-b3b2-366301db9437	\N	2026-08-25 17:28:04.287479+00
ca6c5c49-b877-461a-bcc6-c5313912f867	8420420131	3	484	woodshop	harvest	84e5c8b4-5e52-4713-b78a-43e6ac91ff74	\N	2026-08-25 17:27:15.74339+00
6e285407-b6c1-42b7-8331-3fbdffc982b1	8420420131	3	496	woodshop	harvest	faaf592f-2f74-4406-8632-54f01bb27382	\N	2026-08-25 17:27:57.942241+00
ff05b982-2c7a-4d72-af60-6050636f8083	8420420131	3	487	woodshop	harvest	ee4b485b-004d-40e3-9068-638831b30d7c	\N	2026-08-25 17:27:55.611037+00
6e739fe9-12bf-4b36-9d77-2ca6a6550548	8420420131	3	493	woodshop	harvest	46796371-3de7-4483-a15c-ff7947e9c066	\N	2026-08-25 17:27:57.338717+00
e12aab86-69dc-4ea2-a13f-9663391d6636	144022504	4	20	skate	run_complete	63ed0887-caea-4ea6-9d6d-2fbac0b53192	\N	2026-08-26 09:31:46.025424+00
ba6c0df8-2f76-4ce6-a628-42f3dab9f3f3	144022504	8	28	skate	run_complete	8250a85f-79fb-4e4b-af1f-e6595306d181	\N	2026-08-26 09:32:03.908219+00
93789e44-1c5b-482e-9e71-c97d84fa7869	144022504	8	36	skate	run_complete	85e0fddf-d0f9-4b4f-be9e-482fef1bc523	\N	2026-08-26 09:32:20.486086+00
cbacb01f-0920-4ad6-bbde-24da449431b5	144022504	11	47	skate	run_complete	4a2190fc-63f1-4e40-a5d0-c9454d3047cb	\N	2026-08-26 09:32:41.085976+00
c7b79757-4dfb-497c-8bb9-7f7e4545697a	144022504	8	55	skate	run_complete	3067bc1f-d63b-45cc-849d-371efbf3c740	\N	2026-08-26 09:33:00.290156+00
4cc7b52a-9226-4ca4-9a4e-8c4360c4708f	144022504	14	69	skate	run_complete	e97fc06e-c577-4aab-8b3f-0fdf90432f24	\N	2026-08-26 09:33:56.300343+00
3fb0480e-1714-449a-84db-5639cfa802bc	144022504	3	72	skate	run_complete	b344c259-0be0-41e5-bf13-d3377346b357	\N	2026-08-26 09:34:07.486743+00
56680c75-471f-45f9-8751-e95c8d534b22	144022504	18	90	skate	run_complete	5af11338-9630-4dcf-952e-15c1dbe22f8d	\N	2026-08-26 09:34:34.902747+00
d30a9a8f-d4a4-44f7-ad61-4e4c3a26ebdf	144022504	1	91	woodshop	serve	40149a3d-9ba8-4c5a-9e44-96ba45d97b7d	\N	2026-08-26 09:34:57.438507+00
88c6245f-fb89-4623-89c9-8dfeb44949bc	144022504	1	92	woodshop	serve	98f26575-e0a6-4d2d-8d9f-7a9acb749640	\N	2026-08-26 09:48:33.932538+00
cf0183ba-06bf-4fdb-a28d-dad735500854	144022504	1	93	woodshop	serve	6207dc92-d75c-4f49-8008-79f409e9c2b5	\N	2026-08-26 09:48:43.156235+00
c8e9ab9b-c295-458d-a054-beb17152a45e	8420420131	3	508	woodshop	harvest	126dd963-84e5-4e30-a22c-0ec701f86715	\N	2026-08-27 09:27:26.495391+00
8a075170-a296-4401-9fd2-d143a6c10f12	229866794	6	17	skate	run_complete	a7547e7a-1e0a-497d-9d26-4b6e904925ac	\N	2026-09-03 04:25:53.875024+00
ec448fc0-4956-4b05-b37b-569b05d729c8	229866794	6	23	skate	run_complete	266fa0e4-b656-4f24-a621-2ca2704baf1b	\N	2026-09-03 04:26:04.037436+00
1396fdb4-c538-4c5e-bba1-049e4db73018	229866794	1	24	skate	run_complete	71d40a86-8535-4828-a373-8630ba43d56f	\N	2026-09-03 14:29:38.936694+00
4eacbc26-d2a6-4b7c-9aab-63ec6c0172e9	229866794	4	28	skate	run_complete	f36d0336-5ece-40a3-9530-c1c52951e4e8	\N	2026-09-03 14:29:51.236509+00
a67dd642-c7c5-413f-97af-7001b66cff03	565855709	3	27	woodshop	harvest	8ea34c08-da67-46a4-a39d-7de1f8b57e53	\N	2026-09-11 08:41:24.314723+00
46fded9e-1b21-4ea9-87de-6a09c7bf74be	565855709	3	30	woodshop	harvest	768b6b5f-f885-490f-9fd0-0e9745cc912f	\N	2026-09-11 08:41:24.639336+00
305e8f48-ba1e-4ecc-8c2e-876c18c52ead	565855709	3	33	woodshop	harvest	a7f3447b-f4e6-46bf-a15c-ed59fb0ff6e4	\N	2026-09-11 08:41:32.228335+00
5872c35e-5a35-4b18-9626-c26093f2d6d5	565855709	3	36	woodshop	harvest	26e7194b-26e6-49e0-9477-5c32ddb9b986	\N	2026-09-11 08:41:33.056821+00
364fc4de-9720-4123-aed0-e42ccc1e8be9	565855709	3	39	woodshop	harvest	beec0261-5ab8-4f90-bca9-ca57af5bf708	\N	2026-09-11 08:41:40.512852+00
f65e0516-4109-44c6-8392-5990f1a99082	565855709	3	42	woodshop	harvest	aca03738-e0a2-4f95-8edc-e08ed9b25b49	\N	2026-09-11 08:41:40.112968+00
c0f15403-00d4-4309-b23b-78232307ca1c	565855709	3	45	woodshop	harvest	13c6f68e-74ed-4aba-a9b1-638e7d22ccbd	\N	2026-09-11 08:41:48.261123+00
5216a7bc-36a2-4f43-9b53-acb00951cb98	565855709	3	48	woodshop	harvest	fda2a948-6e8b-4e42-a162-060ea185a2c6	\N	2026-09-11 08:41:48.609267+00
6c5bc272-61f3-43a8-8c0a-c42429c0c9f6	565855709	3	51	woodshop	harvest	39c62011-f998-456f-b813-c36dd84e5d9e	\N	2026-09-11 08:41:56.128985+00
8fc394f1-db68-4bb3-8b57-09db068f84be	565855709	3	54	woodshop	harvest	159fc91d-e863-465d-a4a6-6f69faf4e1f5	\N	2026-09-11 08:41:56.266871+00
5ce3b7da-638e-4a76-8f3f-d81476bb6e2d	565855709	3	57	woodshop	harvest	d3bc5c0f-9ea2-4dc4-b3a0-0cccb16544fc	\N	2026-09-11 08:42:04.041537+00
6799f1c7-f503-4f8c-897c-355eae90d7ee	565855709	3	60	woodshop	harvest	2973930e-1c02-4ee5-ad9d-13678f0dc8cb	\N	2026-09-11 08:42:04.459174+00
c3859b42-5e39-4a04-ae2d-2e68aa366cc1	565855709	3	63	woodshop	harvest	f821a804-5568-4d41-8f6e-e1fb171cff4a	\N	2026-09-11 08:42:13.571402+00
1dc0f262-101b-4818-bcfb-97036c6e25fd	565855709	3	66	woodshop	harvest	04068c6b-4dfc-4c3c-9ecd-6dd62805e0d5	\N	2026-09-11 08:42:13.904969+00
8767bb43-4f7f-4cf7-baf3-3d2f1f3d0156	565855709	3	69	woodshop	harvest	04bbe1a3-48b4-442a-b03e-128422199f51	\N	2026-09-11 08:42:33.17643+00
e98d8a63-4e44-49c1-be51-483d9211beac	565855709	3	72	woodshop	harvest	01633411-0c30-4806-b1be-4203f488a5ae	\N	2026-09-11 08:42:33.323331+00
1a663d26-c210-431a-983e-a089ec1bb97c	565855709	3	75	woodshop	harvest	d5d66590-0c9b-497d-8924-802115728696	\N	2026-09-11 08:42:51.710758+00
2097dbf7-3f1a-409b-a811-64707caf1bdf	565855709	3	78	woodshop	harvest	83cb6b81-f8b5-46ed-aec7-06398006827a	\N	2026-09-11 08:42:52.046315+00
6ef5bfc7-156c-4f4d-8177-20a6cc8ce1fc	565855709	3	81	woodshop	harvest	66d29b02-5944-467d-8ccb-69cd094bcb8e	\N	2026-09-11 08:43:08.369433+00
f821f682-c047-4ab0-9da4-00995c9187df	565855709	3	84	woodshop	harvest	d506f9ad-0f11-44b8-9372-8f73158ef8df	\N	2026-09-11 08:43:09.04933+00
fefdb36c-c415-4c07-bc42-2538f1c1f031	565855709	3	87	woodshop	harvest	052b6255-0b90-4d5e-b5f9-cebb97ff8ef6	\N	2026-09-11 08:43:17.374386+00
12823f63-7112-4250-9edf-23379fb4f31c	565855709	3	90	woodshop	harvest	73e766ea-f810-4dc3-8b66-11525786e252	\N	2026-09-11 08:43:17.619141+00
b3897c22-efd6-4974-8355-5a8c45602445	565855709	3	93	woodshop	harvest	255d8312-5061-4f1a-8ae4-3ef494c8c441	\N	2026-09-11 08:43:24.413059+00
ac40d1f7-6b5b-4dbb-9f46-5bbf58d4996d	565855709	3	96	woodshop	harvest	dbddac77-81cf-4d22-8aa7-b36cfd1c3fdd	\N	2026-09-11 08:43:24.778754+00
6350b2c4-d508-44b8-b9cd-d9c7d1b33f4b	565855709	3	99	woodshop	harvest	ff5e4f94-7a38-4918-a20e-4675537e2641	\N	2026-09-11 08:43:32.113689+00
e9942863-4640-43c6-85d2-4b310c883b83	565855709	3	102	woodshop	harvest	e3284cab-261f-4de8-9dac-c69fc562a02b	\N	2026-09-11 08:43:32.379982+00
8e575662-a951-4343-8a33-bbf85a6383ba	565855709	3	105	woodshop	harvest	1b8480ba-1ab1-408d-8dda-15344a5d477c	\N	2026-09-11 08:43:36.319652+00
1f6f74a2-247f-4c44-83ed-e32eb1f714e6	565855709	3	108	woodshop	harvest	2d7a9af4-5008-4c85-86a6-20d54987c781	\N	2026-09-11 08:43:36.590755+00
e7ec40a1-7f2a-4ac3-9cd8-6b84ef565870	565855709	3	111	woodshop	harvest	82f99da4-bbbf-42b5-8ab4-553e3f2ce6a0	\N	2026-09-11 08:43:40.112324+00
e4209720-107c-4687-b3fa-4049de685981	565855709	3	114	woodshop	harvest	31dee256-93f8-4c43-99eb-bc6dc39f6b92	\N	2026-09-11 08:43:43.994542+00
fe8a3ef8-9722-442c-94dc-809238c3a458	565855709	3	117	woodshop	harvest	0cde15bc-b881-42ed-bfea-f88bba032d7e	\N	2026-09-11 08:43:44.359825+00
ce7f44d1-8d54-4cee-9b99-5a6967dc59ad	565855709	3	120	woodshop	harvest	b643b557-04df-41f5-a5d4-b995352d58e7	\N	2026-09-11 08:43:48.199728+00
33d1df2c-035e-4c64-9dfa-a2bef48ad061	565855709	3	123	woodshop	harvest	87daaee0-c357-4f19-acac-e3ed987e9f1e	\N	2026-09-11 08:43:48.389441+00
410710c8-5601-45f7-9412-4f4b00bc5fe7	565855709	3	153	woodshop	harvest	904c7eca-ce76-4342-86c9-bd8539a54d58	\N	2026-09-11 08:44:08.166613+00
5e239437-ca50-49be-8aba-3e9a57e8a6da	565855709	3	195	woodshop	harvest	6fe4f8cf-779e-470e-b486-b4603397c249	\N	2026-09-11 08:44:36.588293+00
391085ad-466d-4c80-98c3-17b8e31f8683	565855709	3	126	woodshop	harvest	2dcef4bd-781e-4c31-996c-fb077d626ee7	\N	2026-09-11 08:43:52.161405+00
ebc66e43-0b10-4065-9b72-714c995ba59d	565855709	3	156	woodshop	harvest	f94a6a7e-6bd1-4e3d-a3b9-53155ff1d4c8	\N	2026-09-11 08:44:11.981033+00
aeb749b7-4ae2-4102-b2ab-9bfd16950ba1	565855709	3	171	woodshop	harvest	1e737cd5-5773-47d7-93b6-5bbb63491aae	\N	2026-09-11 08:44:20.093209+00
8496f611-7d19-4348-b027-3ef501be4e48	565855709	3	186	woodshop	harvest	ae8fb9cd-4066-4cb6-981f-bff2b7f43681	\N	2026-09-11 08:44:32.142856+00
0ade8988-68d9-413f-b884-63f2ff0c03a5	565855709	3	216	woodshop	harvest	d0d0842c-55a3-4443-93f1-4d68c3182bee	\N	2026-09-11 08:44:52.138651+00
76aead83-83db-46ac-a214-9a1d90ec3420	565855709	3	129	woodshop	harvest	d7c16289-caa9-4b3c-af09-094821d3f96d	\N	2026-09-11 08:43:52.34008+00
d110d08c-f3bf-4673-8ea5-86f7e74838e0	565855709	3	159	woodshop	harvest	301b41bc-5922-49f3-aa3f-eae37ebf01b7	\N	2026-09-11 08:44:12.08891+00
487e94bb-5bee-4b23-b8b4-b4b0e7e08d0b	565855709	3	201	woodshop	harvest	05f2eca0-1ea1-4d76-ae2a-e77fa7e53c7d	\N	2026-09-11 08:44:40.224943+00
4a461973-4489-4b34-9d10-72e0a55dc602	565855709	3	228	woodshop	harvest	6b5019cc-9db9-4e41-9416-44293f01549d	\N	2026-09-11 08:45:00.263231+00
6003087e-d9b7-4eae-a112-75a90e4e7ab5	565855709	3	132	woodshop	harvest	b38dee95-5d78-404e-a6bf-bb95bb0d18d5	\N	2026-09-11 08:43:56.59053+00
6d1f5697-c7f4-4865-886f-845f954f95dc	565855709	3	162	woodshop	harvest	29c4861c-91de-4a8b-8d67-ca32beb6dfc0	\N	2026-09-11 08:44:16.013021+00
ba308b46-f0ed-4ac5-9228-487558d46171	565855709	3	177	woodshop	harvest	55085f8d-e6dd-490b-a191-5ad420324ad0	\N	2026-09-11 08:44:24.252827+00
9946b2bd-576d-47f2-b790-185f88cbcdea	565855709	3	207	woodshop	harvest	a761936e-da33-4c7f-8949-315531d45e0c	\N	2026-09-11 08:44:44.275816+00
8bd82986-70c0-40b6-bf8b-f9f5eb6f7b87	565855709	3	219	woodshop	harvest	b75f48d8-e8f4-4cbb-bd29-13770d3ba909	\N	2026-09-11 08:44:56.184915+00
2c83c52e-bcc6-44d4-a0ed-89986ed2598b	565855709	3	135	woodshop	harvest	9c3c6e0d-e8e8-4840-85da-92355a0e7e02	\N	2026-09-11 08:43:56.783315+00
16ddcb12-2d0e-4d92-99dc-01e7e0f0cdaa	565855709	3	165	woodshop	harvest	88d591e7-907c-4328-a2f8-95920b910c6e	\N	2026-09-11 08:44:16.165059+00
0d56f9ac-f266-4f0b-aa66-cbad2f699feb	565855709	3	180	woodshop	harvest	1b18df9b-98c7-4782-b2b0-a2bb23968529	\N	2026-09-11 08:44:28.178105+00
fac414d6-d799-4d2b-8476-9634ea65cf60	565855709	3	138	woodshop	harvest	71135027-e652-4a3a-bc5e-12d58982af47	\N	2026-09-11 08:44:00.08264+00
eca95d83-d5fd-4501-9412-5ffe3643dab7	565855709	3	183	woodshop	harvest	83972775-f040-4a2a-b268-8db16ef9296c	\N	2026-09-11 08:44:29.063764+00
4486b072-f743-4c71-b666-9f4bb16b2554	565855709	3	210	woodshop	harvest	e1b155dc-bad4-4352-9fb6-3de9166da5c2	\N	2026-09-11 08:44:49.037162+00
cb6d73f2-96d1-48fb-a9e4-9d4361f1f989	565855709	3	225	woodshop	harvest	44da81a2-3ba6-4c4f-8954-6d601f15f5de	\N	2026-09-11 08:45:00.098565+00
8efc3696-508c-4d24-9bed-e668823c1df1	565855709	3	141	woodshop	harvest	2dc4c0b4-ac2b-4a86-b477-e717e58fd1c3	\N	2026-09-11 08:44:00.295067+00
374a3288-be69-4566-aa4f-b6daccc60170	565855709	3	168	woodshop	harvest	09a407a1-3761-4b16-b2cc-0b4796baf2b1	\N	2026-09-11 08:44:19.982352+00
1a71d2c9-cf0e-4446-9a4c-72e625611ed3	565855709	3	198	woodshop	harvest	9ffdb46d-cb49-4199-a4ca-7716c1f7e8ad	\N	2026-09-11 08:44:40.083966+00
9802f9c2-f31e-4593-9bcc-f667d9eeecd8	565855709	3	213	woodshop	harvest	5e85dfff-ab4d-4e3c-865a-af9f3a146927	\N	2026-09-11 08:44:49.380153+00
41e9e9c5-6bc6-4a74-a061-bb5609ff2403	565855709	3	144	woodshop	harvest	1cd77310-d104-4fe9-ac8a-5c2e4068582f	\N	2026-09-11 08:44:04.182125+00
6d9ab0f3-b8d2-4d2f-9607-6e9d0a912f5d	565855709	3	189	woodshop	harvest	0ce46d8c-a83d-4aad-9d1e-481a8267cff3	\N	2026-09-11 08:44:32.755011+00
2297e4bd-5f1d-4ba1-a958-1a598bad8dd6	565855709	3	147	woodshop	harvest	78ca52e1-53f1-43cc-84c5-063ee4a50884	\N	2026-09-11 08:44:04.40945+00
60796d39-2ee2-45e6-b005-d424714596d1	565855709	3	174	woodshop	harvest	e3d2cfef-f361-4027-8e37-332effd0236c	\N	2026-09-11 08:44:24.088062+00
c07bffe5-d16d-4553-8899-69c905929d1f	565855709	3	204	woodshop	harvest	b62ac1e3-006c-4f4a-96b9-24c3241cf5c1	\N	2026-09-11 08:44:44.067605+00
14822b47-8549-4eca-8569-e3a4a3760960	565855709	3	150	woodshop	harvest	50b5d894-1e88-4ee9-86f0-1a30c9e4a381	\N	2026-09-11 08:44:07.99571+00
bad572b7-b9d3-45b3-a12f-b1ac12b033ba	565855709	3	192	woodshop	harvest	0fb8fdab-e2a2-464a-819e-8a97baa1bec5	\N	2026-09-11 08:44:36.317431+00
60e9a706-52d9-4a96-a831-97ff5db1baaa	565855709	3	222	woodshop	harvest	e6e19fda-1cb4-47e7-b2ba-ad788877241f	\N	2026-09-11 08:44:56.345104+00
808058d4-8273-4f6f-81ed-3734b4a2b2d6	565855709	3	231	woodshop	harvest	79801baf-1926-42fc-8137-1c9d0bb8af4e	\N	2026-09-11 08:45:04.32469+00
ab55f340-af84-4f74-97d4-b8a43baeaed5	565855709	3	234	woodshop	harvest	06c1356e-81c5-422a-929b-05100849ab9a	\N	2026-09-11 08:45:04.47057+00
7b2f15b8-58cf-4d07-a125-769442105457	565855709	3	237	woodshop	harvest	0f5b060c-505e-4fca-9c91-2b8fc4c215e2	\N	2026-09-11 08:45:08.055157+00
25b9636f-63ba-4b5c-8635-95e45f9a19d5	565855709	3	240	woodshop	harvest	a5770584-fa28-44b4-8452-ccd1e39887fa	\N	2026-09-11 08:45:08.22831+00
0da53b53-dffd-403c-9e97-c708430ca801	565855709	3	243	woodshop	harvest	72a44814-da9e-471c-ace4-1ea53f3f3ef7	\N	2026-09-11 08:45:12.035264+00
51657c30-4a47-4d35-b369-303e2884a6d4	565855709	3	246	woodshop	harvest	fedd83d7-ed92-41dd-b326-05aed55b71fa	\N	2026-09-11 08:45:12.231066+00
15f479d6-9a59-4780-8c66-7e6c375d3623	565855709	3	249	woodshop	harvest	acfa7f5a-6b85-4083-9232-f15f5bf2787f	\N	2026-09-11 08:45:16.071202+00
56d3d39a-b3bd-40ea-ab15-8b1448984451	565855709	3	252	woodshop	harvest	c98060f5-80b1-416a-ba89-8f240d366afb	\N	2026-09-11 08:45:16.209391+00
510d016e-c9c6-414d-af19-5714f3e761ad	565855709	3	255	woodshop	harvest	d568a919-5851-4f4a-b9a0-3c3b013d8cf7	\N	2026-09-11 08:45:26.904782+00
3d8c3247-0009-43a0-a615-a979ba97dd21	565855709	3	258	woodshop	harvest	e38df93d-b867-496f-9e7c-9eae5afe18ef	\N	2026-09-11 08:45:27.06949+00
1ef9556e-d1e7-4871-8c59-d2c08f553584	565855709	3	261	woodshop	harvest	fbaa84c9-e696-41fb-b30b-1935c4b9dd95	\N	2026-09-11 08:45:32.347573+00
181eecb1-db97-460e-992d-2d453a826f00	565855709	3	264	woodshop	harvest	87876c69-285e-4c88-baa0-c84d19d13533	\N	2026-09-11 08:45:32.557439+00
30f4280a-4ebb-475e-9c78-38951705d12b	565855709	3	267	woodshop	harvest	b666a1a4-da73-4beb-967d-b43b3f303618	\N	2026-09-11 08:45:36.476067+00
7aeb128e-c999-4632-8966-6bada856733e	565855709	3	270	woodshop	harvest	817c4826-22c3-4a3d-9110-5fd742f27b5e	\N	2026-09-11 08:45:36.636597+00
fdfdc500-b216-4b01-a6e7-50a5bb3da72a	565855709	3	273	woodshop	harvest	f18e37b1-42ed-4385-b04b-f029ed0a45cd	\N	2026-09-11 08:45:40.185758+00
02160683-b319-41c7-aa32-8a0f4d467dc7	565855709	3	276	woodshop	harvest	0a32bd99-9e88-457a-9c98-6908918f5817	\N	2026-09-11 08:45:40.344449+00
2e3cfe47-2a6a-4bef-afb8-a8beba7168e6	565855709	3	279	woodshop	harvest	b1c2c6cf-f353-46fb-afae-03943ee79718	\N	2026-09-11 08:45:44.186703+00
65906a22-8533-4636-988a-9cc5a99e7142	565855709	3	282	woodshop	harvest	173ce165-6ea1-4fd9-8411-7c95d93dfa7c	\N	2026-09-11 08:45:44.382267+00
2cae2e77-a340-48de-9529-b962cd6cba8f	565855709	3	285	woodshop	harvest	1cb5bda4-7ca2-432a-b475-dee3c288ee76	\N	2026-09-11 08:46:48.755685+00
c22e81d2-d9a5-461b-9c3a-e79d36b64c4a	565855709	3	288	woodshop	harvest	b89890e0-8f5c-4393-acb3-d2cae8e14812	\N	2026-09-11 08:46:49.120798+00
d232cb28-86be-44b2-8ea5-afd411cc29a7	565855709	3	291	woodshop	harvest	a6d0153b-b82f-4bef-8465-4c093586260a	\N	2026-09-11 08:46:52.650719+00
74eda68d-923a-465a-9b94-9e94faa363fc	565855709	3	294	woodshop	harvest	a965bcbd-2a1e-45de-b6da-5ed0cd819df5	\N	2026-09-11 08:46:52.882244+00
59b97b83-1cdd-4d0b-9b89-86a88841ea74	565855709	3	297	woodshop	harvest	9ddd3988-8ae8-4d32-b631-927e02594967	\N	2026-09-11 08:46:56.640865+00
03fa74e4-cf5c-47cc-bb4e-77a5efd07e5e	565855709	3	300	woodshop	harvest	fe463367-0c9c-441d-b187-420ada71a86a	\N	2026-09-11 08:46:56.823365+00
044357b2-f58c-45f1-9b91-dab3f65cfe3f	565855709	3	303	woodshop	harvest	f6427bee-9120-4426-820f-4a1e5445ae88	\N	2026-09-11 08:47:00.614247+00
40fa0a57-9e27-42f2-965a-163f7183eff4	565855709	3	306	woodshop	harvest	e45c5c7c-fed6-46c7-a69d-f39eef509aa1	\N	2026-09-11 08:47:00.78068+00
08ccb630-2a84-4c84-a9c3-c5ebf9579134	565855709	3	309	woodshop	harvest	5e9cfa0b-5ee9-4ee3-af48-3be59a569028	\N	2026-09-11 08:47:04.668012+00
02f4cbab-ca37-401f-a818-9c9a7fd0ff19	565855709	3	312	woodshop	harvest	44944064-7e62-4e7e-b4f0-4bfae4c413de	\N	2026-09-11 08:47:08.599496+00
a787292d-e527-4c12-81f1-90db52265dab	565855709	3	315	woodshop	harvest	5c7a005b-106f-441b-8983-8ef9829148a5	\N	2026-09-11 08:47:09.074094+00
731713d8-cfe8-495e-9669-d9b0a6e25c18	565855709	3	318	woodshop	harvest	1a16339c-089d-4c7f-897c-265ec1753fd0	\N	2026-09-11 08:47:12.679814+00
9256805d-c94e-4989-b5f4-19f7e204b082	565855709	3	321	woodshop	harvest	0966e41e-b0d9-416f-a556-355d115daa9d	\N	2026-09-11 08:47:12.795224+00
386dd99c-f0db-4122-a3dc-5bcdf26d0284	565855709	3	324	woodshop	harvest	aa412c9d-1ba9-44de-80be-939882c1491c	\N	2026-09-11 08:47:16.499997+00
8bb9655d-bc42-42a3-bb93-bb10b87073e4	565855709	3	327	woodshop	harvest	e82a3559-b246-44d4-86dc-bb27a0ca7674	\N	2026-09-11 08:47:16.609879+00
45c2601e-37b5-45f8-88b3-03fc23d1fdaf	134224325	1	1	skate	run_complete	eef1a049-7e2b-42e5-87c9-99e4fb2c31c4	\N	2026-09-13 08:24:14.327887+00
43d242ca-6fef-414f-950e-25294be65281	134224325	2	3	skate	run_complete	9901ba85-221e-4933-8b5e-58a786ede1d6	\N	2026-09-13 08:24:21.225005+00
38c4ff1e-cec0-409f-957c-b8408ecb9d90	134224325	9	12	skate	run_complete	f7fdd608-ed65-472b-893b-e136f6dd8d48	\N	2026-09-13 08:24:38.855+00
7e254108-7027-47df-940a-2e8951484625	134224325	2	14	skate	run_complete	46896940-f22f-4a38-ab8f-319a56b054ae	\N	2026-09-13 08:24:46.749597+00
04d05193-66ca-44bf-b318-414a1b3f4028	134224325	13	27	skate	run_complete	45393ef0-4041-4440-b6ad-681d1930b804	\N	2026-09-13 08:25:04.473937+00
bd988e0c-4f28-4efc-b7c8-12a636be53e2	134224325	15	42	skate	run_complete	10949c99-3f7f-45d4-886d-adb08b3657b0	\N	2026-09-13 08:25:23.146918+00
d89c6b8f-7e98-46b1-915d-5af373d67115	134224325	3	45	skate	run_complete	6fde5c01-8a05-4ff3-be8c-fc2b8ca74864	\N	2026-09-13 08:25:30.649057+00
b7943301-0424-4603-b957-e49bda5b2a38	134224325	1	46	woodshop	serve	8885c88a-aafd-4fb6-a695-169860b9ba58	\N	2026-09-13 08:26:07.926761+00
e13146c4-b616-4c22-acdf-a2098a539499	134224325	1	47	woodshop	serve	a8608454-ac3e-4da3-a8dc-f1225bd64694	\N	2026-09-13 08:26:21.570694+00
c6007992-2cf6-494f-9e49-e854afbdc8ec	134224325	1	48	woodshop	serve	c85cc37e-b433-46cc-b128-03574bc0e500	\N	2026-09-13 08:26:26.227791+00
0861a3be-dbc2-4fb4-9e13-24e4d623aeb5	134224325	1	49	woodshop	serve	54c6170e-c02f-4f39-8cc1-f271f0bc168d	\N	2026-09-13 08:26:41.251646+00
d413f17a-284b-416c-8d31-b940492f2274	134224325	1	50	woodshop	serve	326c4efa-3cf9-4b9d-a150-7ccd2a700bf8	\N	2026-09-13 08:27:01.66772+00
c6103685-912d-4b55-93a9-b788d4161610	8420420131	12	520	skate	run_complete	12271f6a-d7fa-4dab-9afc-3669280a29f4	\N	2026-10-08 14:55:04.653829+00
de942eb9-40ef-48de-8554-d7ff23621d46	8420420131	1	521	skate	run_complete	ff6f06ae-c099-475d-b678-3e30f216104f	\N	2026-10-08 14:55:10.079845+00
326e3f97-97e7-477e-9d1f-60d7fb75d3c9	8420420131	16	537	skate	run_complete	97ca6a9c-88d1-4e62-a356-050c2a1100a9	\N	2026-10-08 14:55:36.902683+00
becf4ac3-3533-43a0-b368-347ecc8aa8af	8420420131	1	538	skate	run_complete	23748159-ae49-45be-938c-944593ccf28c	\N	2026-10-08 14:55:42.132437+00
70320a10-e13e-4a42-a1a7-68c20d47f9e5	468902464	5	5	skate	run_complete	1b66b225-66e6-4d08-90f2-a6336b2b4882	\N	2026-11-03 13:48:39.084792+00
\.


--
-- Data for Name: strain_of_day_log; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.strain_of_day_log (id, action, strain_id, strain_name, discount_percent, expires_at, admin_telegram_id, created_at) FROM stdin;
1	clear	-pink-oreoz	💗 Pink Oreoz	\N	\N	8420420131	2026-04-12 13:52:16.124388+00
2	clear	-black-truffle	🖤 Black Truffle	\N	\N	8420420131	2026-04-12 13:58:55.387374+00
3	clear	joker-candy	Joker Candy	\N	\N	8420420131	2026-04-14 10:48:31.477489+00
4	clear	dipz	DIPZ	\N	\N	8420420131	2026-04-14 10:49:01.805146+00
5	clear	super-lemon-haze	SUPER LEMON HAZE	\N	\N	8420420131	2026-04-15 12:23:03.922282+00
\.


--
-- Data for Name: strain_reviews; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.strain_reviews (id, telegram_id, strain_id, order_id, rating, comment, created_at, approved) FROM stdin;
\.


--
-- Data for Name: strains; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.strains (id, name, category, thc_percent, cbd_percent, effect, flavor_profile, description, price_per_gram, available_grams, image_url, is_available, is_strain_of_day, strain_of_day_discount, strain_of_day_set_at, created_at, video_url, strain_of_day_since, strain_of_day_until, is_bestseller, name_en, description_en, effect_en, flavor_profile_en, strain_type_en, discount_percent, sale_price, discount_active, discount_until, is_best_seller, is_new_arrival, new_arrival_until, display_order, sale_active, sale_until, new_until, garden_eligible) FROM stdin;
8915fd5e-3387-48e8-9ec2-c864341b0b76	Lemon Cherry Gelato	hybrid	27	\N	Effects\n⚡ Energetic\n💡 Creative\n😊 Euphoric\n🎯 Focused	Flavor Profile\n🍋 Bright Lemon Citrus\n🍒 Sweet Cherry Candy\n🍦 Creamy Gelato Finish\n\nAroma\nFresh citrus peel, sweet berries, tropical fruit, and a light earthy spice.	Lemon Cherry Gelato is a vibrant sativa-dominant hybrid that delivers a burst of citrus sweetness blended with ripe cherry notes and creamy gelato undertones. Known for its uplifting and energetic character, this strain is perfect for daytime adventures, creative projects, social gatherings, and staying focused throughout the day.\n\nExpect a smooth, flavorful smoke packed with refreshing lemon zest, sweet cherries, and a subtle creamy finish. The high begins with an instant wave of euphoria and motivation, gradually developing into a clear-headed, focused experience that keeps you productive while maintaining a positive mood.	600	100	/assets/uploads/98bc1f54.webp	t	f	0	\N	2026-06-06 12:46:40.283264+00	\N	\N	\N	f	Lemon Cherry Gelato	FLAVOR: Sweet Cherry, Lemon Zest, Berry Candy, Creamy Gelato, Gassy Finish\nAROMA: Ripe Cherries, Fresh Citrus, Sweet Cream, Earthy Spice, Subtle Gas\nTERPENES: Caryophyllene, Limonene, Myrcene (typical reported profile)	EFFECTS: Euphoric, Happy, Relaxed, Calm, Uplifted	🍋 Cannabis Sommelier Note\nLemon Cherry Gelato is a celebrated dessert-style cultivar known for its rich, layered aromatic profile.\nThe first impression reveals sweet, ripe cherries balanced by bright lemon zest. As the profile develops, creamy vanilla gelato, berry candy and delicate earthy spices emerge.\nA subtle gassy finish adds depth and complexity, creating a memorable combination of fruity sweetness, citrus freshness and creamy dessert notes.\nIts dense, resin-coated flowers often display vibrant green and purple hues with fiery orange pistils.	Hybrid 	0	\N	f	\N	t	t	\N	0	f	\N	\N	t
b9e0158e-f6c8-4502-9146-2e182b8d7c68	🍨 GELATO 41 — BACIO GELATO	indica	29	\N	\nОжидаемые эффекты: Эйфория, улучшение настроения, приятное расслабление и спокойствие.	Вкус: Сливочное мороженое, ваниль, сладкое печенье, землистые и газовые нотки.\nАромат: Сладкий десертный, кремовый, с пряными и перечными оттенками.\nОсновные терпены: Кариофиллен, лимонен, мирцен.	Лучшее время: Вторая половина дня и вечер.\nЗаметка сомелье: Gelato 41 — культовая десертная генетика с богатым сливочно-сладким профилем. В аромате переплетаются ваниль, печенье, землистые специи и характерные газовые нотки. Плотные смолистые соцветия делают этот сорт особенно узнаваемым.	800	200	/assets/uploads/dbeedb16.webp	t	f	0	\N	2026-10-13 08:48:24.270406+00	\N	\N	\N	f	🍨 GELATO 41 — BACIO GELATO	BEST TIME: Afternoon / Evening\nSOMMELIER NOTE: Gelato 41, also known as Bacio Gelato, is a legendary dessert-style cultivar with a rich, creamy flavor profile. Sweet vanilla and cookie notes blend with earthy spice and a distinctive gassy finish. Its dense, resin-coated flowers and complex aroma make it a standout member of the Gelato family.	EFFECTS: Euphoric, Uplifting, Relaxing, Calming	FLAVOR: Creamy Ice Cream, Sweet Vanilla, Cookies, Earthy Spice, Gassy Finish\nAROMA: Sweet Dessert, Creamy, Earthy, Light Pepper\nTERPENES: Caryophyllene, Limonene, Myrcene	Indica 	0	\N	f	\N	f	f	\N	0	f	\N	\N	t
741e4bff-b202-4c79-990e-31c3b818765b	PAPAYA FIYA	indica	29	\N	EFFECTS\n\n😊 Euphoric\n🌴 Relaxing\n✨ Happy\n😌 Calm Body\n💭 Smooth Mind	FLAVOR\n\n🥭 Sweet Papaya\n🍍 Tropical Mango\n🍬 Fruity Candy\n🥥 Creamy Finish	Papaya Fiya is a tropical indica-dominant hybrid celebrated for its exotic fruit-forward terpene profile and beautifully resin-coated flowers. Dense buds display vibrant shades of green with bright orange pistils beneath a heavy layer of sparkling trichomes.\n\nIts aroma combines ripe papaya, juicy mango, tropical candy, and creamy sweetness with a subtle earthy finish, creating a smooth and flavorful experience from beginning to end.\n\nPapaya Fiya is appreciated for its rich tropical character, premium appearance, and exceptional bag appeal, making it a standout choice for lovers of fruit-forward cultivars.	350	100	/assets/uploads/8e56c883.webp	t	f	42	2026-08-09 13:45:41.149993+00	2026-07-15 11:10:22.947596+00	\N	\N	\N	f	PAPAYA FIYA	Papaya Fiya is a tropical indica-dominant hybrid celebrated for its exotic fruit-forward terpene profile and beautifully resin-coated flowers. Dense buds display vibrant shades of green with bright orange pistils beneath a heavy layer of sparkling trichomes.\n\nIts aroma combines ripe papaya, juicy mango, tropical candy, and creamy sweetness with a subtle earthy finish, creating a smooth and flavorful experience from beginning to end.\n\nPapaya Fiya is appreciated for its rich tropical character, premium appearance, and exceptional bag appeal, making it a standout choice for lovers of fruit-forward cultivars.	EFFECTS\n\n😊 Euphoric\n🌴 Relaxing\n✨ Happy\n😌 Calm Body\n💭 Smooth Mind	FLAVOR\n\n🥭 Sweet Papaya\n🍍 Tropical Mango\n🍬 Fruity Candy\n🥥 Creamy Finish	Indica 	0	\N	f	\N	f	t	\N	0	f	\N	\N	t
39a8a9b5-d5c3-4f41-b8af-510a20b9a0c2	TROPICAL Z	hybrid	28	\N	Effects:\nRelaxed happiness, euphoric mood, smooth body high, social and chill.	Aroma & Flavor:\nTropical fruits, sweet candy, creamy exotic finish.	Terpenes:\n• Limonene\n• Myrcene\n• Linalool	350	50	/assets/uploads/c6e35698.webp	f	f	10	2026-06-02 15:16:34.166485+00	2026-05-31 14:39:17.84167+00	/assets/uploads/fd0c5efc.mp4	\N	\N	f	TROPICAL Z	Terpenes:\n• Limonene\n• Myrcene\n• Linalool	Effects:\nRelaxed happiness, euphoric mood, smooth body high, social and chill.	Aroma & Flavor:\nTropical fruits, sweet candy, creamy exotic finish.	Hybrid (Balanced)	10	200	f	\N	f	f	\N	0	t	\N	\N	t
87bb9443-de39-4adc-b1f9-c3c7349a8f4d	Cherry inferno	hybrid	29	\N	EFFECTS\n\n⚡ Energetic\n😊 Euphoric\n💡 Creative\n🎯 Focused	\nFlavor:\n🍒 Sweet Cherry\n🔥 Spicy Candy\n🍓 Dark Berries\n⛽ Gassy Finish	BEST TIME\n\n☀️ Daytime\n🌤 Afternoon\n\nTERPENES\n\n🍋 Limonene – Mood Booster\n🌶 Caryophyllene – Relaxation & Balance\n🌿 Myrcene – Body Comfort\n\nDESCRIPTION\n\nCherry Inferno is a powerful sativa-dominant hybrid combining intense cherry sweetness with spicy candy notes and a fiery gas finish.\n\nThe experience starts with an uplifting rush of energy and euphoria that enhances creativity, focus, and social interaction. As the high develops, a warm relaxing sensation spreads through the body while keeping the mind clear and active.\n\nPerfect for daytime adventures, creative projects, gaming sessions, beach days, and hanging out with friends.	350	100	/assets/uploads/9f4aff3d.webp	f	f	0	\N	2026-06-20 09:18:09.092356+00	\N	\N	\N	f	CHERRY INFERNO	BEST TIME\n\n☀️ Daytime\n🌤 Afternoon\n\nTERPENES\n\n🍋 Limonene – Mood Booster\n🌶 Caryophyllene – Relaxation & Balance\n🌿 Myrcene – Body Comfort\n\nDESCRIPTION\n\nCherry Inferno is a powerful sativa-dominant hybrid combining intense cherry sweetness with spicy candy notes and a fiery gas finish.\n\nThe experience starts with an uplifting rush of energy and euphoria that enhances creativity, focus, and social interaction. As the high develops, a warm relaxing sensation spreads through the body while keeping the mind clear and active.\n\nPerfect for daytime adventures, creative projects, gaming sessions, beach days, and hanging out with friends.	EFFECTS\n\n⚡ Energetic\n😊 Euphoric\n💡 Creative\n🎯 Focused	\N	SATIVA 70% | INDICA 30%	0	\N	f	\N	t	t	\N	0	f	\N	\N	t
2b6db071-972f-4545-a3e9-6ce9532383a8	Devil Cherry	hybrid	26	\N	Effects\n⚡ Energetic\n💡 Creative\n😊 Euphoric\n🎯 Focused\n😌 Balanced Relaxation	Flavor Profile\n🍒 Sweet Cherry\n🍓 Ripe Berries\n🌿 Earthy Spice\n🍬 Candy-Like Sweetness\n\nAroma\nFresh cherries, sweet fruit, floral undertones, and a hint of peppery earthiness.	THC: 22–28%\nType: Balanced Hybrid (50% Sativa / 50% Indica)\nTerpenes: Limonene • Caryophyllene • Myrcene\n\nWoody Weedpecker Recommendation:\n“Laugh More. Live Higher.” Devil Cherry delivers a delicious cherry-forward experience with balanced effects that uplift the mind, spark creativity, and keep you feeling relaxed, happy, and ready for whatever the day brings. 🍒🔥✨\nDevil Cherry is a perfectly balanced hybrid that combines sweet cherry flavors with a powerful euphoric uplift and smooth physical relaxation. This 50/50 hybrid offers the ideal harmony between mental stimulation and body comfort, making it a versatile choice for both daytime activities and relaxed evening sessions.\n\nThe flavor profile is dominated by rich ripe cherries, sweet berry notes, and subtle earthy spice. Devil Cherry delivers an immediate wave of happiness and motivation, followed by a calm, focused state that keeps you engaged, creative, and social without feeling overly heavy.	350	50	/assets/uploads/cc5998c9.webp	f	f	0	\N	2026-06-06 13:05:13.931349+00	/assets/uploads/28e7d48f.mp4	\N	\N	f	\N	\N	\N	\N	\N	0	\N	f	\N	t	f	\N	0	f	\N	\N	t
bf7341fd-2bd9-4249-8319-6875e9dc54ef	AGENT ORANGE	sativa	23	\N	ЭФФЕКТЫ\n⚡ Бодрость\n😊 Хорошее настроение\n🎨 Творческий настрой\n💬 Общительность\n🎯 Концентрация	ВКУС\n🍊 Сочный апельсин\n🍊 Сладкий мандарин\n🍋 Цитрусовая цедра\n🌿 Травянисто-пряное послевкусие\n\nАРОМАТ\nЯркий цитрусовый аромат со свежим апельсином и мандарином. Дополняется сладкими фруктовыми, травянистыми и лёгкими пряно-землистыми оттенками.\n\nТЕРПЕНЫ\n• Терпинолен\n• Мирцен\n• Кариофиллен\n• Пинен	ЛУЧШЕЕ ВРЕМЯ\n☀️ День\n🌤 После обеда\n\nЗАМЕТКА СОМЕЛЬЕ\nAgent Orange — яркий цитрусовый сорт с узнаваемым ароматом свежего апельсина и сладкого мандарина. Травянистые и пряные оттенки делают профиль более сложным. Отличный вариант для любителей свежих цитрусовых ароматов и бодрого дневного характера.	350	100	/assets/uploads/c871be0d.webp	t	f	0	\N	2026-08-26 15:59:38.073653+00	\N	\N	\N	f	AGENT ORANGE	BEST TIME\n☀️ Daytime\n🌤 Afternoon\n\nSOMMELIER NOTE\nAgent Orange is a vibrant citrus-forward cultivar known for its fresh orange and sweet tangerine character. Herbal and spicy nuances add complexity to the profile, making it an expressive choice for citrus lovers and daytime sessions.	EFFECTS\n⚡ Energetic\n😊 Uplifting\n🎨 Creative\n💬 Social\n🎯 Focused	FLAVOR\n🍊 Juicy Orange\n🍊 Sweet Tangerine\n🍋 Citrus Zest\n🌿 Herbal-Spicy Finish\n\nAROMA\nA bright citrus aroma led by fresh orange and sweet tangerine, complemented by fruity, herbal, and subtle spicy-earthy undertones.\n\nTERPENES\n• Terpinolene\n• Myrcene\n• Caryophyllene\n• Pinene	Sativa	0	\N	f	\N	f	t	\N	0	f	\N	\N	t
bbead3d9-0eb5-4e6b-abec-c82842102166	E-85 × ZOAP	hybrid	25	\N	EFFECTS\n⚡ Euphoric • 🎯 Focused • 😌 Relaxed • 🎨 Creative	FLAVOR\n🧼 Candy Soap • 🍊 Citrus • 🍍 Tropical Fruit • ⛽ Gas\n\nAROMA\nExotic candy, citrus peel, tropical fruit, creamy soap, and light diesel notes.\n\nTERPENES\nLimonene • Caryophyllene • Myrcene	E-85 × Zoap combines exotic candy sweetness with tropical fruit and signature Zoap creaminess. Dense resin-coated flowers produce a balanced high that delivers mental clarity, uplifting energy, and comfortable body relaxation.	350	100	/assets/uploads/7cd1e23b.webp	f	f	0	\N	2026-07-27 16:49:05.92924+00	/assets/uploads/bfaf6795.mp4	\N	\N	f	E-85 × ZOAP	E-85 × Zoap combines exotic candy sweetness with tropical fruit and signature Zoap creaminess. Dense resin-coated flowers produce a balanced high that delivers mental clarity, uplifting energy, and comfortable body relaxation.	EFFECTS\n⚡ Euphoric • 🎯 Focused • 😌 Relaxed • 🎨 Creative	FLAVOR\n🧼 Candy Soap • 🍊 Citrus • 🍍 Tropical Fruit • ⛽ Gas\n\nAROMA\nExotic candy, citrus peel, tropical fruit, creamy soap, and light diesel notes.\n\nTERPENES\nLimonene • Caryophyllene • Myrcene	Hybrid 	0	\N	f	\N	t	f	\N	0	f	\N	\N	t
e3077e2b-b83f-4f58-aef9-a940828e8416	🔫 COLT 45	sativa	27	\N	EFFECTS: ⚡ Energetic • 🎯 Focused • 😊 Euphoric • 🎨 Creative • ☀️ Uplifting\nBEST TIME: Daytime / Afternoon	FLAVOR: 🍋 Citrus • 🌲 Fresh Pine • 🌿 Herbal Spice • ⛽ Gassy Finish\nAROMA: Bright citrus and fresh pine with herbal, earthy and slightly gassy undertones.\nTERPENES: Limonene • Caryophyllene • Pinene • Myrcene	SOMMELIER NOTE:\nColt 45 has a sharp, energetic aromatic profile. Fresh citrus and pine lead the experience, followed by herbal spice and a distinctive gassy finish. A bold profile with plenty of character.	350	100	/assets/uploads/fda6d78c.webp	t	f	0	\N	2026-09-27 07:42:25.037284+00	\N	\N	\N	f	COLT 45	SOMMELIER NOTE:\nColt 45 has a sharp, energetic aromatic profile. Fresh citrus and pine lead the experience, followed by herbal spice and a distinctive gassy finish. A bold profile with plenty of character.	EFFECTS: ⚡ Energetic • 🎯 Focused • 😊 Euphoric • 🎨 Creative • ☀️ Uplifting\nBEST TIME: Daytime / Afternoon	FLAVOR: 🍋 Citrus • 🌲 Fresh Pine • 🌿 Herbal Spice • ⛽ Gassy Finish\nAROMA: Bright citrus and fresh pine with herbal, earthy and slightly gassy undertones.\nTERPENES: Limonene • Caryophyllene • Pinene • Myrcene	Sativa 	0	\N	f	\N	f	t	\N	0	f	\N	\N	t
49398b5d-925b-4c02-b0a7-b85055498aa4	L.A. ULTRA	indica	29	\N	ЭФФЕКТЫ\n😌 Глубокое расслабление\n😊 Эйфория\n🧠 Спокойствие\n🛋️ Телесный комфорт\n🌙 Расслабленное настроение	ВКУС\n🍇 Тёмные ягоды\n🍬 Сладкие конфеты\n🌿 Землистые ноты\n⛽ Газово-пряное послевкусие\n\nАРОМАТ\nНасыщенный сладко-землистый аромат с тёмными ягодами, лёгкой конфетной сладостью и выраженными газово-пряными оттенками.\n\nТЕРПЕНЫ\n• Кариофиллен\n• Мирцен\n• Лимонен\n• Линалоол	ЛУЧШЕЕ ВРЕМЯ\n🌆 Вечер\n🌙 Ночь\n\nЗАМЕТКА СОМЕЛЬЕ\nL.A. Ultra — насыщенный сорт с тёмным сладко-землистым характером. Ягодная сладость постепенно переходит в газовые, пряные и землистые оттенки, создавая более глубокий и тяжёлый профиль. Хороший вариант для спокойного вечернего отдыха.	350	100	/assets/uploads/d533932b.webp	f	f	0	\N	2026-08-26 16:07:52.257873+00	\N	\N	\N	f	L.A. ULTRA	BEST TIME\n🌆 Evening\n🌙 Night\n\nSOMMELIER NOTE\nL.A. Ultra has a rich, dark sweet-and-earthy character. Berry sweetness develops into gassy, spicy, and earthy nuances, creating a deeper and heavier aromatic profile. A flavorful choice for a calm, relaxed evening.	EFFECTS\n😌 Deep Relaxation\n😊 Euphoric\n🧠 Calm\n🛋️ Body Comfort\n🌙 Mellow	FLAVOR\n🍇 Dark Berries\n🍬 Sweet Candy\n🌿 Earthy Notes\n⛽ Gassy-Spicy Finish\n\nAROMA\nA rich sweet-earthy aroma with dark berries, subtle candy sweetness, and pronounced gassy-spicy undertones.\n\nTERPENES\n• Caryophyllene\n• Myrcene\n• Limonene\n• Linalool	Indica 	0	\N	f	\N	f	t	\N	0	f	\N	\N	t
5055817b-7fad-445b-80e4-acee20c850d9	PINK OREOZ	indica	32	\N	EFFECTS\n😌 Deep Relaxation\n😊 Euphoric\n🧠 Calm Mind\n💖 Happy Mood\n💤 Smooth Body Melt	FLAVOR\n🍓 Sweet Strawberry\n🍪 Oreo Cookies\n🍦 Vanilla Cream\n🍬 Candy\n\nAROMA\nA rich dessert aroma of sweet strawberries, creamy vanilla, chocolate cookies, and sugary candy with subtle earthy undertones.\n\nTERPENES\n• Caryophyllene\n• Limonene\n• Myrcene\n• Linalool	Pink Oreoz is a premium indica-dominant hybrid created for lovers of rich dessert cultivars. Dense, frosty flowers display vibrant shades of lime green with pink and purple highlights beneath a thick blanket of sparkling trichomes.\n\nIts luxurious terpene profile blends sweet strawberries, creamy vanilla, chocolate cookies, and sugary candy into an unforgettable dessert-inspired aroma. Every inhale is smooth, rich, and flavorful, leaving behind sweet cookie notes with a creamy finish.\n\nThe experience begins with a pleasant wave of happiness before settling into a calming full-body relaxation. Perfect for quiet evenings, movies, music, gaming, or simply unwinding after a long day.\n\nPink Oreoz is prized for its exceptional bag appeal, complex dessert profile, and premium-quality flower.	350	100	/assets/uploads/b1f61a01.webp	t	f	0	\N	2026-07-15 11:28:21.448665+00	\N	\N	\N	f	PINK OREOZ	Pink Oreoz is a premium indica-dominant hybrid created for lovers of rich dessert cultivars. Dense, frosty flowers display vibrant shades of lime green with pink and purple highlights beneath a thick blanket of sparkling trichomes.\n\nIts luxurious terpene profile blends sweet strawberries, creamy vanilla, chocolate cookies, and sugary candy into an unforgettable dessert-inspired aroma. Every inhale is smooth, rich, and flavorful, leaving behind sweet cookie notes with a creamy finish.\n\nThe experience begins with a pleasant wave of happiness before settling into a calming full-body relaxation. Perfect for quiet evenings, movies, music, gaming, or simply unwinding after a long day.\n\nPink Oreoz is prized for its exceptional bag appeal, complex dessert profile, and premium-quality flower.	EFFECTS\n😌 Deep Relaxation\n😊 Euphoric\n🧠 Calm Mind\n💖 Happy Mood\n💤 Smooth Body Melt	FLAVOR\n🍓 Sweet Strawberry\n🍪 Oreo Cookies\n🍦 Vanilla Cream\n🍬 Candy\n\nAROMA\nA rich dessert aroma of sweet strawberries, creamy vanilla, chocolate cookies, and sugary candy with subtle earthy undertones.\n\nTERPENES\n• Caryophyllene\n• Limonene\n• Myrcene\n• Linalool	Indica 	0	\N	f	\N	f	t	\N	0	f	\N	\N	t
13b842cb-e400-459f-913b-d2f68b71791b	DOUBLE UP	hybrid	29	\N	EFFECTS\n😊 Happy • 💪 Relaxed • 💬 Social • ⚡ Uplifting	FLAVOR\n🍬 Candy • 🍓 Berry • 🌲 Pine • ⛽ Diesel\n\nAROMA\nSweet berries, creamy candy, fresh pine, and earthy diesel.\n\nTERPENES\nCaryophyllene • Myrcene • Pinene	Double Up delivers rich candy flavors layered with berries and pine. The experience begins with a positive cerebral uplift before transitioning into a soothing body relaxation, making it suitable for both socializing and quiet evenings.	350	100	/assets/uploads/65c24efa.webp	f	f	0	\N	2026-07-27 16:47:04.410567+00	/assets/uploads/8337ea0e.mp4	\N	\N	f	DOUBLE UP	Double Up delivers rich candy flavors layered with berries and pine. The experience begins with a positive cerebral uplift before transitioning into a soothing body relaxation, making it suitable for both socializing and quiet evenings.	EFFECTS\n😊 Happy • 💪 Relaxed • 💬 Social • ⚡ Uplifting	FLAVOR\n🍬 Candy • 🍓 Berry • 🌲 Pine • ⛽ Diesel\n\nAROMA\nSweet berries, creamy candy, fresh pine, and earthy diesel.\n\nTERPENES\nCaryophyllene • Myrcene • Pinene	Hybrid 	0	\N	f	\N	f	f	\N	0	f	\N	\N	t
7c75806d-3743-4e17-a288-df7e4a3a8e89	SUBZERO CHERRY	indica	28	\N	ЭФФЕКТЫ\n😊 Эйфория\n😌 Расслабление\n✨ Хорошее настроение\n🧘 Спокойствие\n🌙 Телесное расслабление	ВКУС\n🍒 Спелая сладкая вишня\n🍬 Вишнёвые конфеты\n🍋 Лёгкие цитрусовые нотки\n🍦 Сливочно-десертные оттенки\n🌿 Землистое послевкусие\nАРОМАТ\nНасыщенный вишнёво-фруктовый аромат со сладкими конфетными нотами. По мере раскрытия появляются сливочные, цитрусовые и лёгкие землистые оттенки.\nТЕРПЕНЫ\nЛимонен, кариофиллен, мирцен, линалоол — предполагаемый профиль, требующий подтверждения для конкретной партии.	ЛУЧШЕЕ ВРЕМЯ\nВечер / Ночь\nЗАМЕТКА СОМЕЛЬЕ\nSubzero Cherry — сорт с выразительным вишнёвым характером и сладким десертным профилем. На первый план выходят спелая вишня и фруктовые конфеты, за которыми раскрываются сливочные и слегка землистые оттенки. Интересный ароматический профиль для ценителей ягодных сортов.	450	200	/assets/uploads/31ed4ff4.webp	t	f	0	\N	2026-09-21 10:14:22.413923+00	\N	\N	\N	f	SUBZERO CHERRY	BEST TIME\nEvening / Night\nSOMMELIER NOTE\nSubzero Cherry features an expressive cherry character with a sweet, dessert-inspired aromatic profile. Ripe cherry and fruity candy lead the experience, followed by creamy and subtly earthy nuances. A layered profile for enthusiasts of rich berry and cherry aromas.	EFFECTS\n😊 Euphoric\n😌 Relaxed\n✨ Happy\n🧘 Calm\n🌙 Body Relaxation	FLAVOR\n🍒 Sweet Ripe Cherry\n🍬 Cherry Candy\n🍋 Light Citrus Notes\n🍦 Creamy Dessert Notes\n🌿 Earthy Finish\nAROMA\nA rich cherry-forward aroma with sweet fruity and candy-like notes, gradually developing creamy, citrus, and subtle earthy undertones.\nTERPENES\nLimonene, Caryophyllene, Myrcene, Linalool — a suggested profile requiring confirmation for the specific batch.	Weed Indica 	0	\N	f	\N	t	t	\N	0	f	\N	\N	t
colt-45	ORANGE VELVET	sativa	27	0.1	\N	\N	\N	350	40	/assets/uploads/8b73221d.webp	t	f	10	2026-06-02 15:15:39.023907+00	2026-04-28 13:27:34.365038+00	\N	\N	\N	f	\N	91 Octane\n\nEnglish\n\nType:\nIndica-Dominant Hybrid (Powerful & Heavy)\n\nTHC:\n~25–30%\n\nTerpenes:\n• Caryophyllene\n• Myrcene\n• Limonene\n• Humulene\n\nEffects:\nPowerful body high, deep relaxation, stress relief, euphoric, sedative.\n\nFlavor & Aroma:\nDiesel • Gas • Earthy • Pungent • Spicy\n\nVibe:\nHeavy, relaxing, sedative, perfect for night time.\n\nBest Time:\nEvening / Night\n\nPotency:\n★★★★★☆\n\nPrice:\n350 THB\n\nDescription:\n91 Octane is a premium indica-dominant hybrid known for its intense gas-forward profile and powerful full-body effects. Rich in Caryophyllene, Myrcene, Limonene, and Humulene, this strain delivers deep physical relaxation, stress relief, and a calming euphoric sensation. Expect strong diesel aromas with earthy and spicy undertones. Perfect for evening sessions, movie nights, or unwinding after a long day.	\N	\N	\N	50	200	f	\N	t	t	\N	0	t	\N	\N	t
6cc19642-4670-4806-8c29-9ba4bb5723e1	MIMOSA x ORANGE PUNCH	sativa	28	\N	EFFECTS\n⚡ Energetic\n😊 Euphoric\n💡 Creative\n🎯 Focused	FLAVOR\n🍊 Fresh Orange\n🍋 Citrus Punch\n🥭 Tropical Fruit\n🍬 Sweet Candy Finish\n\nAROMA\nA powerful burst of fresh orange peel, sweet citrus, tropical fruit, and subtle floral notes.	BEST TIME\n☀️ Daytime\n🌤 Afternoon\n\nDESCRIPTION\n\nMimosa x Orange Punch is a vibrant sativa-dominant hybrid bursting with sweet citrus flavors and uplifting energy. Combining the legendary Mimosa with Orange Punch, this strain delivers an intense orange aroma and a smooth, fruity smoke that keeps you motivated, social, and inspired.\n\nExpect a fast-acting cerebral buzz that boosts mood, sparks creativity, and fills your day with positive vibes. Perfect for social events, outdoor adventures, creative projects, and anyone looking for a flavorful daytime companion.\n\nTERPENES\nLimonene • Caryophyllene • Myrcene\n\nLAUGH MORE. LIVE HIGHER.	350	100	/assets/uploads/0e4df44f.webp	f	f	0	\N	2026-06-16 15:47:27.206212+00	/assets/uploads/92990e62.mp4	\N	\N	f	MIMOSA x ORANGE PUNCH	BEST TIME\n☀️ Daytime\n🌤 Afternoon\n\nDESCRIPTION\n\nMimosa x Orange Punch is a vibrant sativa-dominant hybrid bursting with sweet citrus flavors and uplifting energy. Combining the legendary Mimosa with Orange Punch, this strain delivers an intense orange aroma and a smooth, fruity smoke that keeps you motivated, social, and inspired.\n\nExpect a fast-acting cerebral buzz that boosts mood, sparks creativity, and fills your day with positive vibes. Perfect for social events, outdoor adventures, creative projects, and anyone looking for a flavorful daytime companion.\n\nTERPENES\nLimonene • Caryophyllene • Myrcene\n\nLAUGH MORE. LIVE HIGHER.	EFFECTS\n⚡ Energetic\n😊 Euphoric\n💡 Creative\n🎯 Focused	FLAVOR\n🍊 Fresh Orange\n🍋 Citrus Punch\n🥭 Tropical Fruit\n🍬 Sweet Candy Finish\n\nAROMA\nA powerful burst of fresh orange peel, sweet citrus, tropical fruit, and subtle floral notes.	 Sativa Dominant Hybrid	0	350	f	\N	t	t	\N	0	f	\N	\N	t
620b86b8-f082-46e7-9c0a-6a8f52cc368f	GRAND MASTER SEXY	indica	30	\N	ЭФФЕКТЫ\n😌 Глубокое расслабление\n😊 Эйфория\n✨ Хорошее настроение\n🧘 Спокойствие\n🌙 Телесное расслабление	ВКУС\n🍇 Сладкий виноград\n🫐 Тёмные спелые ягоды\n🍬 Фруктовые конфеты\n🍦 Нежные сливочные оттенки\n🌶️ Лёгкое пряно-землистое послевкусие\nАРОМАТ\nПредполагаемый ароматический профиль сочетает насыщенные виноградные и ягодные ноты со сладкими конфетными оттенками. На фоне могут раскрываться сливочные, землистые и слегка пряные нюансы, придающие аромату глубину.\nТЕРПЕНЫ\nПредполагаемый профиль: мирцен, кариофиллен, лимонен и линалоол. Точный состав требует подтверждения анализом конкретной партии.	ЛУЧШЕЕ ВРЕМЯ\nВечер / Ночь\nЗАМЕТКА СОМЕЛЬЕ\nGrand Master Sexy — сорт, для которого мы предлагаем насыщенный ягодно-десертный профиль. Сладкий виноград и тёмные ягоды создают яркую фруктовую основу, а сливочные и слегка пряные оттенки добавляют глубину и характер.\nПри дегустации стоит обратить внимание на выраженность виноградных нот, характер ягодной сладости и продолжительность послевкусия, чтобы составить точное описание твоей партии.	350	100	/assets/uploads/0eb247e5.webp	t	f	0	\N	2026-09-24 14:53:48.947255+00	\N	\N	\N	f	GRAND MASTER SEXY	BEST TIME\nEvening / Night\nSOMMELIER NOTE\nGrand Master Sexy is presented with a rich berry-dessert aromatic concept. Sweet grape and dark berries form a vibrant fruity foundation, while creamy and subtly spicy nuances add depth and character.\nDuring tasting, pay particular attention to the intensity of the grape notes, the character of the berry sweetness, and the length of the finish to establish an accurate sensory description of this batch.	EFFECTS\n😌 Deep Relaxation\n😊 Euphoric\n✨ Happy\n🧘 Calm\n🌙 Body Relaxation	FLAVOR\n🍇 Sweet Grape\n🫐 Dark Ripe Berries\n🍬 Fruity Candy\n🍦 Creamy Notes\n🌶️ Light Spicy & Earthy Finish\nAROMA\nThe proposed aromatic profile combines rich grape and dark berry notes with sweet candy-like nuances. Creamy, earthy, and subtly spicy undertones may add depth and complexity.\nTERPENES\nSuggested profile: Myrcene, Caryophyllene, Limonene, and Linalool. Exact terpene composition requires batch-specific confirmation.	Indica 	0	\N	f	\N	f	t	\N	0	f	\N	\N	t
b2c9daf6-c53a-406f-9f11-c340bee8253f	CAJUN MINTZ	sativa	28	\N	ЭФФЕКТЫ\n⚡ Бодрость\n😊 Эйфория\n🎨 Творческий настрой\n💬 Общительность\n😌 Мягкое расслабление\nВозможные субъективные эффекты. Индивидуальная реакция зависит от состава, дозы и чувствительности человека	THC\n25–32% — заявленный диапазон. Точное содержание зависит от партии.\nВКУС\n🌿 Свежая мята\n🍬 Сладкие мятные конфеты\n🌶️ Пряные оттенки\n🍋 Лёгкая цитрусовая свежесть\n🌲 Травянисто-землистое послевкусие\nАРОМАТ\nПредполагаемый ароматический профиль сочетает прохладные мятные ноты со сладкими и пряными оттенками. На фоне могут раскрываться свежие травы, лёгкая цитрусовая цедра и землистые нюансы.\nТЕРПЕНЫ\nПредполагаемый профиль: лимонен, кариофиллен, пинен и мирцен. Точный терпеновый состав требует подтверждения анализом конкретной партии.\n	ЛУЧШЕЕ ВРЕМЯ\nДень / После обеда\nЗАМЕТКА СОМЕЛЬЕ\nCajun Mintz — сорт, для которого мы предлагаем контрастный мятно-пряный профиль. Прохладная свежесть мяты сочетается со сладкими конфетными оттенками, а пряные и травянистые ноты добавляют аромату глубину.\nПри дегустации стоит обратить внимание на выраженность мяты, характер сладости и наличие пряного послевкусия. Это поможет составить точное описание твоей партии.	350	100	/assets/uploads/05879d22.webp	t	f	0	\N	2026-09-24 07:51:29.960134+00	\N	\N	\N	f	CAJUN MINTZ	FLAVOR\n🌿 Fresh Mint\n🍬 Sweet Mint Candy\n🌶️ Spicy Notes\n🍋 Light Citrus Freshness\n🌲 Herbal & Earthy Finish\nAROMA\nThe proposed aromatic profile combines cool minty notes with sweet and spicy nuances. Fresh herbs, subtle citrus zest, and earthy undertones may add depth and complexity.\nTERPENES\nSuggested profile: Limonene, Caryophyllene, Pinene, and Myrcene. Exact terpene composition requires batch-specific confirmation.	EFFECTS\n⚡ Energetic\n😊 Euphoric\n🎨 Creative\n💬 Social\n😌 Light Relaxation	BEST TIME\nDaytime / Afternoon\nSOMMELIER NOTE\nCajun Mintz is presented with a contrasting mint-and-spice aromatic concept. Cool mint freshness meets sweet candy-like nuances, while spicy and herbal notes add depth to the profile.\nDuring tasting, pay particular attention to the intensity of the mint, the character of the sweetness, and the presence of a spicy finish to establish an accurate sensory description of this batch.	Sativa	0	\N	f	\N	f	f	\N	0	f	\N	\N	t
c25e43c7-2451-45a5-a0ef-875bbf94a92b	RUNTZ BUTTONZ	hybrid	28	\N	ЭФФЕКТЫ\n😊 Эйфория\n✨ Хорошее настроение\n🎨 Творческий настрой\n💬 Общительность\n😌 Расслабление	ВКУС\n🍬 Сладкие фруктовые конфеты\n🍓 Спелые ягоды\n🍇 Виноградная сладость\n🍦 Нежные сливочные оттенки\n⛽ Лёгкое газовое послевкусие\nАРОМАТ\nПредполагаемый ароматический профиль сочетает сладкие фруктовые конфеты, спелые ягоды и виноградные оттенки. На фоне могут раскрываться сливочные, слегка землистые и газовые нюансы, добавляющие аромату глубину.\nТЕРПЕНЫ\nПредполагаемый профиль: лимонен, кариофиллен, мирцен и линалоол. Точный состав требует подтверждения анализом конкретной партии.	ЛУЧШЕЕ ВРЕМЯ\nПосле обеда / Вечер\nЗАМЕТКА СОМЕЛЬЕ\nRuntz Buttonz — сорт, для которого мы предлагаем насыщенный конфетно-фруктовый профиль. Сладость ягод и винограда сочетается с нежными сливочными оттенками, а лёгкое газовое послевкусие добавляет характер.\nПри дегустации стоит обратить внимание на выраженность фруктовой сладости, наличие сливочных нот и характер послевкусия. Это поможет составить точное описание твоей партии.	350	100	/assets/uploads/aba6d655.webp	t	f	0	\N	2026-09-24 14:50:17.725808+00	\N	\N	\N	f	RUNTZ BUTTONZ	BEST TIME\nAfternoon / Evening\nSOMMELIER NOTE\nRuntz Buttonz is presented with a rich candy-fruit aromatic concept. Sweet berry and grape notes meet delicate creamy nuances, while a subtle gassy finish adds character.\nDuring tasting, pay particular attention to the intensity of the fruity sweetness, the presence of creamy notes, and the character of the finish to establish an accurate sensory description of this batch.	EFFECTS\n😊 Euphoric\n✨ Happy\n🎨 Creative\n💬 Social\n😌 Relaxed	FLAVOR\n🍬 Sweet Fruity Candy\n🍓 Ripe Berries\n🍇 Sweet Grape\n🍦 Creamy Notes\n⛽ Light Gassy Finish\nAROMA\nThe proposed aromatic profile combines sweet fruity candy, ripe berries, and grape-like nuances. Creamy, lightly earthy, and subtle gassy undertones may add depth and complexity.\nTERPENES\nSuggested profile: Limonene, Caryophyllene, Myrcene, and Linalool. Exact terpene composition requires batch-specific confirmation.\n	Hybrid 	0	\N	f	\N	f	f	\N	0	f	\N	\N	t
52b8e389-0f7b-45ab-aa7c-96acab315b13	ORANGE BUD	sativa	24	\N	ЭФФЕКТЫ\n⚡ Энергичный\n😊 Эйфорический\n☀️ Поднимает настроение\n🎨 Творческий\n💬 Общительный	ВКУС\n🍊 Сочный апельсин\n🍬 Сладкий цитрус\n🍋 Цедра мандарина\n🌿 Свежие травы\n🌶️ Лёгкий пряный финиш\n\nАРОМАТ\nЯркий цитрусовый профиль с доминирующим ароматом свежего апельсина и мандариновой цедры. На фоне раскрываются сладкие, травяные и слегка пряные оттенки.\n\nТЕРПЕНЫ\n• Лимонен\n• Мирцен\n• Кариофиллен\n• Пинен	ЛУЧШЕЕ ВРЕМЯ\n☀️ День / После обеда\n\nЗАМЕТКА СОМЕЛЬЕ\nOrange Bud — классический цитрусовый сорт с очень узнаваемым апельсиновым характером. Сначала раскрывается сочная сладость свежего апельсина и мандарина, затем появляются травяные и слегка пряные оттенки. Свежий и выразительный профиль для любителей ярких цитрусовых сортов.	350	100	/assets/uploads/5c727109.webp	t	f	0	\N	2026-10-08 09:33:10.196861+00	\N	\N	\N	f	ORANGE BUD	BEST TIME\n☀️ Daytime / Afternoon\n\nSOMMELIER NOTE\nOrange Bud is a classic citrus cultivar with a distinctive orange character. Juicy orange and sweet tangerine lead the profile, followed by fresh herbal and lightly spicy nuances. Bright, refreshing, and expressive.	EFFECTS\n⚡ Energetic\n😊 Euphoric\n☀️ Uplifting\n🎨 Creative\n💬 Social	FLAVOR\n🍊 Juicy Orange\n🍬 Sweet Citrus\n🍋 Tangerine Zest\n🌿 Fresh Herbs\n🌶️ Light Spicy Finish\n\nAROMA\nA bright citrus-forward profile dominated by fresh orange and tangerine zest, followed by sweet, herbal, and subtly spicy undertones.\n\nTERPENES\n• Limonene\n• Myrcene\n• Caryophyllene\n• Pinene	Sativa 	0	\N	f	\N	f	f	\N	0	f	\N	\N	t
5a9dcd0b-1e27-4961-821d-dcb359698508	SUPER LEMON HAZE	sativa	27	0.2	ЭФФЕКТЫ\n⚡ Энергичность\n🎯 Концентрация\n😊 Эйфория\n🎨 Творческий настрой\n☀️ Поднятие настроения	ВКУС\n🍋 Свежий лимон\n🍬 Цитрусовые конфеты\n🌿 Свежие травы\n🌲 Хвоя\n\nАРОМАТ\nЯркий аромат лимонной цедры и сладких цитрусов с нотами свежих трав, хвои и лёгким пряным послевкусием.\n\nТЕРПЕНЫ\n• Лимонен\n• Мирцен\n• Кариофиллен\n• Пинен	🏆 CANNABIS CUP CHAMPION\n\nЗАМЕТКА СОМЕЛЬЕ\nЛегендарный сатива-доминантный сорт с ярким цитрусовым профилем. В аромате доминирует свежий лимон, дополненный травянистыми, хвойными и слегка пряными нотами. Super Lemon Haze ценят за бодрый и энергичный характер, подходящий для активного дня, общения и творчества.	450	100	/assets/uploads/44946301.webp	t	f	0	\N	2026-06-01 06:30:53.460965+00	\N	\N	\N	f	SUPER LEMON HAZE	BEST TIME\n☀️ Daytime\n🌤 Afternoon\n\n🏆 CANNABIS CUP CHAMPION\n\nSOMMELIER NOTE\nA legendary sativa-dominant strain with a bright citrus-forward profile. Fresh lemon leads the aroma, complemented by herbal, pine, and subtle spicy notes. Super Lemon Haze is known for its lively, energetic character, making it a great choice for an active, social, and creative daytime experience.	EFFECTS\n⚡ Energetic\n🎯 Focused\n😊 Euphoric\n🎨 Creative\n☀️ Uplifting	FLAVOR\n🍋 Fresh Lemon\n🍬 Citrus Candy\n🌿 Fresh Herbs\n🌲 Pine\n\nAROMA\nBright lemon zest and sweet citrus with fresh herbal, pine, and subtle spicy notes.\n\nTERPENES\n• Limonene\n• Myrcene\n• Caryophyllene\n• Pinene	Sativa	0	\N	f	\N	f	t	\N	0	f	\N	\N	t
576bf586-eb34-4e6b-8d81-edf1f85b3562	🍏 GREEN APPLE KUSH	hybrid	26	\N	ЭФФЕКТЫ: 😊 эйфория • ✨ хорошее настроение • 🎨 творческий настрой • 😌 расслабление • 🧘 спокойствие.	ТЕРПЕНЫ: предполагаемо Limonene • Caryophyllene • Myrcene • Pinene.\n\nВКУС: 🍏 зелёное яблоко • 🍬 кисло-сладкие конфеты • 🍋 свежая цитрусовая кислинка • 🌲 хвойные оттенки • 🌿 землисто-травяной финиш.\n\nАРОМАТ: предполагаемый свежий кисло-сладкий профиль с зелёным яблоком на первом плане. Далее могут раскрываться цитрусовые, хвойные, травяные и классические Kush-оттенки.	ЛУЧШЕЕ ВРЕМЯ: после обеда / вечер.\n\nЗАМЕТКА СОМЕЛЬЕ: Green Apple Kush интересен прежде всего контрастом: яркая кисло-сладкая яблочная свежесть сверху и более глубокий землисто-хвойный Kush-характер в послевкусии.	350	100	/assets/uploads/79ad4efa.webp	t	f	0	\N	2026-09-27 07:49:30.730443+00	\N	\N	\N	f	🍏 GREEN APPLE KUSH	BEST TIME: Afternoon / Evening.\n\nSOMMELIER NOTE: Green Apple Kush is presented around a contrast of crisp, sweet-and-sour apple freshness and a deeper earthy, pine-forward Kush character on the finish.	EFFECTS: 😊 Euphoric • ✨ Happy • 🎨 Creative • 😌 Relaxed • 🧘 Calm.	FLAVOR: 🍏 Green Apple • 🍬 Sweet & Sour Candy • 🍋 Citrus Tartness • 🌲 Pine Notes • 🌿 Earthy Herbal Finish.\n\nAROMA: A proposed crisp sweet-and-sour profile led by green apple, potentially developing citrus, pine, herbal and classic Kush-like undertones.\n\nTERPENES: Suggested profile: Limonene • Caryophyllene • Myrcene • Pinene.	Hybrid 	0	\N	f	\N	f	f	\N	0	f	\N	\N	t
21425064-8687-42a5-a7bc-83875c7091fe	Lsd25	indica	25	\N	ЭФФЕКТЫ\n😊 Эйфория\n🎨 Творческий настрой\n😌 Глубокое расслабление\n🧘 Спокойствие\n🌙 Телесное расслабление	ВКУС\n🍇 Тёмные ягоды\n🍬 Сладкие конфеты\n🍋 Цитрус\n🌿 Землисто-травяные ноты\n⛽ Лёгкий газовый финиш\n\nАРОМАТ\nГлубокий сладко-ягодный аромат с цитрусовыми и землистыми оттенками. При раскрытии появляются травяные, пряные и лёгкие газовые ноты.\n\nТЕРПЕНЫ\n• Мирцен\n• Кариофиллен\n• Лимонен\n• Пинен	ЛУЧШЕЕ ВРЕМЯ\n🌆 Вечер / Ночь\n\nЗАМЕТКА СОМЕЛЬЕ\nLSD-25 — необычный сорт с тёмным, сладким и многослойным профилем. Ягодно-конфетная сладость постепенно переходит в цитрусовые, землистые и слегка газовые оттенки. Особенно интересен для любителей насыщенных ароматических профилей.	350	100	/assets/uploads/785c5c93.webp	t	f	0	\N	2026-10-08 09:18:10.122917+00	\N	\N	\N	f	LSD25	BEST TIME\n🌆 Evening / Night\n\nSOMMELIER NOTE\nLSD-25 is a distinctive cultivar with a dark, sweet, and layered aromatic profile. Berry-candy sweetness leads into citrus, earthy herbs, and a subtle gassy finish, creating a bold and memorable combination.	EFFECTS\n😊 Euphoric\n🎨 Creative\n😌 Deeply Relaxed\n🧘 Calm\n🌙 Body Relaxation	FLAVOR\n🍇 Dark Berries\n🍬 Sweet Candy\n🍋 Citrus\n🌿 Earthy Herbs\n⛽ Light Gassy Finish\n\nAROMA\nA deep sweet-berry aroma layered with citrus and earthy notes, gradually developing herbal, spicy, and subtly gassy undertones.\n\nTERPENES\n• Myrcene\n• Caryophyllene\n• Limonene\n• Pinene	Indica 	0	\N	f	\N	f	t	\N	0	f	\N	\N	t
3d6c2e02-26d3-4d69-9897-85b458e39326	Dipz	sativa	27	\N	ЭФФЕКТЫ\n⚡ Энергичный\n😊 Эйфорический\n🎨 Творческий\n💬 Общительный\n😌 Лёгкое расслабление	ВКУС\n🍇 Сладкий виноград\n🍬 Фруктовые конфеты\n🫐 Спелые ягоды\n🍦 Сливочные ноты\n⛽ Лёгкий газовый финиш\n\nАРОМАТ\nЯркий сладко-фруктовый аромат с виноградом, спелыми ягодами и конфетными нотами. Затем раскрываются сливочные оттенки и лёгкий газовый финиш.\n\nТЕРПЕНЫ\n• Лимонен\n• Кариофиллен\n• Мирцен\n• Линалоол	ЛУЧШЕЕ ВРЕМЯ\nДень / После обеда / Ранний вечер\n\nCANNABIS CUP 2024 — 4 МЕСТО 🏆\n\nО SYNDICATE\nSyndicate — команда, регулярно участвующая в различных соревнованиях и конкурсах, посвящённых качеству каннабиса. DIPZ занял 4-е место на Cannabis Cup в 2024 году, став одним из заметных представителей их генетики.	350	100	/assets/uploads/56ec9854.webp	t	f	0	\N	2026-10-08 09:24:55.87916+00	\N	\N	\N	f	Dipz	BEST TIME\nDaytime / Afternoon / Early Evening\n\nCANNABIS CUP 2024 — 4TH PLACE 🏆\n\nABOUT SYNDICATE\nSyndicate is a cannabis team that regularly participates in competitions focused on flower quality. DIPZ took 4th place at the Cannabis Cup in 2024, making it one of the standout cultivars from their genetics.	EFFECTS\n⚡ Energetic\n😊 Euphoric\n🎨 Creative\n💬 Social\n😌 Light Relaxation	FLAVOR\n🍇 Sweet Grape\n🍬 Fruity Candy\n🫐 Ripe Berries\n🍦 Creamy Notes\n⛽ Light Gassy Finish\n\nAROMA\nA vibrant sweet and fruity aroma with grape, ripe berries, and candy notes, layered with creamy undertones and a subtle gassy finish.\n\nTERPENES\n• Limonene\n• Caryophyllene\n• Myrcene\n• Linalool	Sativa 	0	\N	f	\N	t	t	\N	0	f	\N	\N	t
b588dfba-bc48-41e2-8b82-b7dbb0f73fdb	KHALIFA KUSH	indica	26	\N	ЭФФЕКТЫ\n😊 Эйфория\n😌 Расслабление\n🧘 Спокойствие\n✨ Хорошее настроение\n🌙 Телесное расслабление	ВКУС\n🍋 Лимон и цитрус\n🌲 Сосна\n🌿 Свежие травы\n⛽ Выраженный газовый финиш\n\nАРОМАТ\nНасыщенный землисто-газовый аромат с яркими нотами лимона, свежей сосны и трав. По мере раскрытия появляются пряные и слегка сладковатые оттенки.\n\nТЕРПЕНЫ\n• Лимонен\n• Кариофиллен\n• Мирцен\n• Пинен	ЛУЧШЕЕ ВРЕМЯ\n🌆 Вечер / Ночь\n\nЗАМЕТКА СОМЕЛЬЕ\nKhalifa Kush — классический OG-профиль для любителей ярких газовых и хвойно-цитрусовых ароматов. Сначала раскрываются лимон и свежая сосна, после чего появляются землистые, травяные и пряно-газовые оттенки.	350	100	/assets/uploads/b038f607.webp	t	f	0	\N	2026-10-08 09:28:23.242976+00	\N	\N	\N	f	KHALIFA KUSH	BEST TIME\n🌆 Evening / Night\n\nSOMMELIER NOTE\nKhalifa Kush delivers a classic OG-style profile built around gas, fresh pine, and bright citrus. Lemon and pine lead the experience before developing into earthy, herbal, and spicy-gassy nuances.	EFFECTS\n😊 Euphoric\n😌 Relaxed\n🧘 Calm\n✨ Happy\n🌙 Body Relaxation	FLAVOR\n🍋 Lemon & Citrus\n🌲 Fresh Pine\n🌿 Herbal Notes\n⛽ Strong Gassy Finish\n\nAROMA\nA rich earthy and gassy aroma with bright lemon, fresh pine, and herbal notes, developing subtle spicy and slightly sweet undertones.\n\nTERPENES\n• Limonene\n• Caryophyllene\n• Myrcene\n• Pinene	Indica	0	\N	f	\N	t	t	\N	0	f	\N	\N	t
bbb41d1f-8763-4bb7-8540-f0a80527bb7a	🥛 MILK MONKEY	indica	27	\N	ВОЗМОЖНЫЕ ЭФФЕКТЫ / POTENTIAL EFFECTS\n😊 Эйфория\n😌 Расслабление\n✨ Изменение настроения\n🧘 Ощущение спокойствия\nЭффекты индивидуальны и зависят от состава, дозы и чувствительности человека.	ВКУС / FLAVOR\n🥛 Сливочный крем\n🍦 Сладкая ваниль\n🍌 Спелый банан\n🍪 Сладкое печенье\n🌿 Лёгкое землистое послевкусие\nАРОМАТ / AROMA\nПредполагаемый десертный профиль со сладкими сливочно-ванильными оттенками. В зависимости от конкретной партии могут ощущаться фруктовые, печеньевые и лёгкие землистые ноты.\nТЕРПЕНЫ / TERPENES\nТочный состав уточняется. Для описания конкретной партии необходимы результаты анализа или данные производителя.	ЛУЧШЕЕ ВРЕМЯ / BEST TIME\nУточняется после дегустации и оценки характеристик партии.\nЗАМЕТКА СОМЕЛЬЕ\nMilk Monkey — название, которое отлично подходит для десертной коллекции Woody WeedPecker. Предлагаемый вкусовой образ строится вокруг нежного сливочного крема, сладкой ванили, спелого банана и печенья. При дегустации стоит отдельно оценить сладость на вдохе, плотность сливочных нот и характер послевкусия, чтобы составить точное описание именно твоего сорта.	350	100	/assets/uploads/c2610d07.webp	t	f	0	\N	2026-10-08 09:42:16.953719+00	\N	\N	\N	f	🥛 MILK MONKEY	BEST TIME\nTo be determined after evaluating the specific batch.\nSOMMELIER NOTE\nMilk Monkey is a name that lends itself to a rich dessert-inspired profile. The proposed flavor concept combines creamy milk, sweet vanilla, ripe banana, and cookie-like notes. During tasting, pay particular attention to the initial sweetness, the depth of the creamy character, and the lingering finish to establish an accurate sensory description of this specific cultivar.	POTENTIAL EFFECTS\n😊 Euphoric\n😌 Relaxed\n✨ Mood Alteration\n🧘 Calm\nEffects vary depending on cannabinoid composition, dose, and individual sensitivity.	FLAVOR\n🥛 Creamy Milk\n🍦 Sweet Vanilla\n🍌 Ripe Banana\n🍪 Sweet Cookies\n🌿 Light Earthy Finish\nAROMA\nA proposed dessert-inspired profile built around sweet creamy vanilla notes. Depending on the specific batch, fruity, cookie-like, and subtle earthy nuances may also be present.\nTERPENES\nExact terpene composition to be confirmed through laboratory testing or producer documentation.	Indica 	0	\N	f	\N	f	f	\N	0	f	\N	\N	t
94bb3ecf-6a2c-43f4-bd32-ff6aae0851b4	POMELO	sativa	26	\N	EFFECTS\n\n😊 Euphoric\n⚡ Uplifting\n💬 Social\n😌 Balanced Relaxation	FLAVOR\n\n🍊 Pomelo\n🍋 Citrus\n🍬 Sweet Candy\n🌿 Fresh Herbs\n\nAROMA\n\nBright pomelo, sweet citrus candy, fresh herbs, and light floral undertones.\n\nTERPENES\n\n• Limonene\n• Pinene\n• Caryophyllene\n• Myrcene	Pomelo is a refreshing balanced hybrid bursting with vibrant citrus aromas and sweet tropical flavors. Dense, crystal-covered buds deliver an uplifting cerebral buzz followed by a smooth and comfortable body relaxation.\n\nIts juicy pomelo profile makes it an excellent daytime companion for social events, beach days, creative projects, or simply enjoying premium flower.	350	3	/assets/uploads/e3f4d91e.webp	f	f	0	\N	2026-07-27 16:36:01.139247+00	/assets/uploads/20cd5d7d.mp4	\N	\N	f	POMELO	Pomelo is a refreshing balanced hybrid bursting with vibrant citrus aromas and sweet tropical flavors. Dense, crystal-covered buds deliver an uplifting cerebral buzz followed by a smooth and comfortable body relaxation.\n\nIts juicy pomelo profile makes it an excellent daytime companion for social events, beach days, creative projects, or simply enjoying premium flower.	EFFECTS\n\n😊 Euphoric\n⚡ Uplifting\n💬 Social\n😌 Balanced Relaxation	FLAVOR\n\n🍊 Pomelo\n🍋 Citrus\n🍬 Sweet Candy\n🌿 Fresh Herbs\n\nAROMA\n\nBright pomelo, sweet citrus candy, fresh herbs, and light floral undertones.\n\nTERPENES\n\n• Limonene\n• Pinene\n• Caryophyllene\n• Myrcene	Sativa	0	\N	f	\N	f	f	\N	0	f	\N	\N	t
joker-candy	Joker Candy	sativa	25	0.1	Energizing, euphoric, creative, boosts mood	Myrcene, Bisabolol, Caryophyllene	Sativa with energizing and euphoric effects. Clear head, light and happy high. Good for experienced users.	350	40	/assets/uploads/4f0e7830.webp	f	f	0	\N	2026-04-28 13:27:34.393751+00	/assets/uploads/b3778305.mp4	\N	\N	f	Joker Candy	Sativa with energizing and euphoric effects. Clear head, light and happy high. Good for experienced users.	Energizing, euphoric, creative, boosts mood	Myrcene, Bisabolol, Caryophyllene	Sativa	0	\N	f	\N	t	t	\N	0	f	\N	\N	t
6a344fa7-f0f4-42e9-ab88-0e9c6a6d3483	SUSHI	hybrid	28	\N	Relaxed body, euphoric head high, mood boost, creative and social vibe.	Terpenes:\n• Limonene\n• Caryophyllene\n• Myrcene	Sommelier Description\n\nSushi is a perfectly balanced hybrid created for connoisseurs who appreciate complexity, flavor, and smooth effects. This exotic top-shelf flower combines creamy gas notes with sweet citrus undertones and a rich earthy funk, delivering a refined and memorable smoking experience.\n\nDominated by Limonene, Caryophyllene, and Myrcene, Sushi offers a relaxing body sensation paired with an uplifting euphoric head high. The result is a comfortable, social, and creative state that works equally well for chilling with friends, enjoying music, or simply elevating your mood after a long day.\n\nFlavor Profile:\nCreamy Gas • Sweet Citrus • Earthy Funk • Light Spice\n\nEffects:\nRelaxed • Euphoric • Creative • Social • Mood Enhancing\n\nPerfect For:\nSunset sessions, social gatherings, creative activities, premium evening relaxation.\n\nWoody Weedpecker Rating:\n⭐⭐⭐⭐⭐ Premium Exotic Hybrid	600	40	/assets/uploads/2ef4da76.webp	f	f	0	\N	2026-05-31 14:01:50.090972+00	/assets/uploads/0636b97b.mp4	\N	\N	f	SUSHI	Sommelier Description\n\nSushi is a perfectly balanced hybrid created for connoisseurs who appreciate complexity, flavor, and smooth effects. This exotic top-shelf flower combines creamy gas notes with sweet citrus undertones and a rich earthy funk, delivering a refined and memorable smoking experience.\n\nDominated by Limonene, Caryophyllene, and Myrcene, Sushi offers a relaxing body sensation paired with an uplifting euphoric head high. The result is a comfortable, social, and creative state that works equally well for chilling with friends, enjoying music, or simply elevating your mood after a long day.\n\nFlavor Profile:\nCreamy Gas • Sweet Citrus • Earthy Funk • Light Spice\n\nEffects:\nRelaxed • Euphoric • Creative • Social • Mood Enhancing\n\nPerfect For:\nSunset sessions, social gatherings, creative activities, premium evening relaxation.\n\nWoody Weedpecker Rating:\n⭐⭐⭐⭐⭐ Premium Exotic Hybrid	Relaxed body, euphoric head high, mood boost, creative and social vibe.	Terpenes:\n• Limonene\n• Caryophyllene\n• Myrcene	Best Time: Evening / Late Afternoon	50	300	f	\N	t	f	\N	0	t	\N	\N	t
aa81c20e-c252-40a7-ad57-9a694de3796a	SUPER BOOF	hybrid	28	\N	ЭФФЕКТЫ\n😊 Эйфория\n🎨 Творческий настрой\n💬 Общительность\n😌 Расслабление\n✨ Хорошее настроение	ВКУС\n🍊 Сладкий апельсин\n🍒 Вишня\n🍓 Красные ягоды\n🍬 Цитрусовые конфеты\n\nАРОМАТ\nЯркий сладко-цитрусовый аромат с сочным апельсином, вишней и спелыми ягодами. Дополняется лёгкими цветочными, землистыми и пряными оттенками.\n\nТЕРПЕНЫ\n• Лимонен\n• Кариофиллен\n• Мирцен\n• Линалоол	ЛУЧШЕЕ ВРЕМЯ\n🌤 После обеда\n🌆 Вечер\n\nЗАМЕТКА СОМЕЛЬЕ\nSuper Boof отличается особенно ярким фруктово-цитрусовым характером. Сочный апельсин сочетается со сладкой вишней и ягодами, а на фоне появляются лёгкие землисто-пряные оттенки. Выразительный ароматный сорт для общения, музыки, творчества и расслабленного отдыха.	400	100	/assets/uploads/cf613663.webp	t	f	0	\N	2026-08-26 15:45:32.585595+00	/assets/uploads/bf741d89.mp4	\N	\N	f	 SUPER BOOF	BEST TIME\n🌤 Afternoon\n🌆 Evening\n\nSOMMELIER NOTE\nSuper Boof stands out for its bold fruit-and-citrus character. Juicy orange blends with sweet cherry and berries, followed by subtle earthy and spicy nuances. An expressive, aromatic cultivar well suited to social sessions, music, creativity, and relaxed downtime.	EFFECTS\n😊 Euphoric\n🎨 Creative\n💬 Social\n😌 Relaxed\n✨ Happy	FLAVOR\n🍊 Sweet Orange\n🍒 Cherry\n🍓 Red Berries\n🍬 Citrus Candy\n\nAROMA\nA vibrant sweet-citrus aroma led by juicy orange, cherry, and ripe berries, complemented by subtle floral, earthy, and spicy undertones.\n\nTERPENES\n• Limonene\n• Caryophyllene\n• Myrcene\n• Linalool	Hybrid 	0	\N	f	\N	f	t	\N	0	f	\N	\N	t
502beb0f-c326-4107-ad96-8773c21b846e	🍬 RUNTZ × LAYER CAKE	indica	30	\N	EFFECTS / ЭФФЕКТЫ\n😊 Euphoric / Эйфория\n😌 Relaxed / Расслабление\n✨ Happy / Хорошее настроение\n🧠 Calm / Спокойствие	FLAVOR / ВКУС\n🍬 Sweet Candy / Сладкие конфеты\n🍓 Fruity Berries / Сладкие ягоды\n🍦 Creamy Vanilla / Сливочная ваниль\n⛽ Gassy Finish / Газовое послевкусие\n\nAROMA / АРОМАТ\nSweet fruity-dessert aroma with creamy vanilla, ripe berries, earthy notes and a distinctive gassy finish.\nСладкий фруктово-десертный аромат со сливочной ванилью, спелыми ягодами, землистыми нотами и характерным газовым оттенком.	FLAVOR / ВКУС\n🍬 Sweet Candy / Сладкие конфеты\n🍓 Fruity Berries / Сладкие ягоды\n🍦 Creamy Vanilla / Сливочная ваниль\n⛽ Gassy Finish / Газовое послевкусие\n\nAROMA / АРОМАТ\nSweet fruity-dessert aroma with creamy vanilla, ripe berries, earthy notes and a distinctive gassy finish.\nСладкий фруктово-десертный аромат со сливочной ванилью, спелыми ягодами, землистыми нотами и характерным газовым оттенком.\n\nTERPENES / ТЕРПЕНЫ\n🌶️ Caryophyllene / Кариофиллен\n🍋 Limonene / Лимонен\n🌿 Myrcene / Мирцен\n🌸 Linalool / Линалоол	600	100	/assets/uploads/1d9d9c6d.webp	t	f	0	\N	2026-08-26 15:19:03.604118+00	/assets/uploads/1ba3195f.mp4	\N	\N	f	🍬 RUNTZ × LAYER CAKE	BEST TIME\n🌆 Evening\n🌙 Night\n\nSOMMELIER NOTE\nA rich dessert-style profile combining the candy-like sweetness of Runtz with the creamy, gassy character of Layer Cake.	EFFECTS\n😊 Euphoric\n😌 Relaxed\n✨ Happy\n🧠 Calm	FLAVOR\n🍬 Sweet Candy\n🍓 Fruity Berries\n🍦 Creamy Vanilla\n⛽ Gassy Finish\n\nAROMA\nA rich fruity-dessert aroma with creamy vanilla, ripe berries, earthy notes, and a distinctive gassy finish.\n\nTERPENES\n• Caryophyllene\n• Limonene\n• Myrcene\n• Linalool	Indica 	0	\N	f	\N	f	t	\N	0	f	\N	\N	t
cdafc73a-6d78-4157-aade-c476e25c12ad	London marker	sativa	29	\N	Effects\n⚡ Energetic\n💡 Creative\n😊 Euphoric\n🎯 Focused\n🗣️ Social & Uplifting	Flavor Profile\n🍋 Bright Citrus\n⛽ Sweet Gas\n🌿 Earthy Spice\n🍬 Sweet Candy Notes\n\nAroma\nFresh citrus peel, diesel undertones, sweet herbs, and a hint of peppery funk.	THC: 24–30%\nType: Sativa-Dominant Hybrid (70% Sativa / 30% Indica)\nTerpenes: Caryophyllene • Limonene • Myrcene\n\nWoody Weedpecker Recommendation:\n“Laugh More. Live Higher.” London Marker is the perfect strain for those who want strong mental stimulation, creative energy, and a happy, focused mindset. A top choice for staying productive while enjoying a flavorful and memorable smoking experience. 🌆🔥🍋✨	350	50	/assets/uploads/e3ab78d4.webp	f	f	0	\N	2026-06-06 13:17:08.010003+00	/assets/uploads/fa600cf6.mp4	\N	\N	f	\N	\N	\N	\N	\N	0	\N	f	\N	f	t	\N	0	f	\N	\N	t
453061b8-31df-4ff3-95e7-33e2db75fd75	PEYOTE GORILLA	indica	31	\N	EFFECTS\n\n😌 Relaxed\n😊 Euphoric\n💪 Powerful\n🌙 Sleepy	FLAVOR\n🍫 Dark Chocolate\n🌿 Earthy Notes\n🌲 Woody & Pine Notes\n🌶️ Light Spice\n🍬 Subtle Sweet Finish\nAROMA\nThe proposed aromatic profile combines rich earthy and woody notes with hints of dark chocolate. Spicy, pine-like, and subtly sweet undertones may add depth and complexity.\nTERPENES\nSuggested profile: Myrcene, Caryophyllene, Limonene, and Pinene. Exact terpene composition requires batch-specific confirmation.	FLAVOR\n🍫 Dark Chocolate\n🌿 Earthy Notes\n🌲 Woody & Pine Notes\n🌶️ Light Spice\n🍬 Subtle Sweet Finish\nAROMA\nThe proposed aromatic profile combines rich earthy and woody notes with hints of dark chocolate. Spicy, pine-like, and subtly sweet undertones may add depth and complexity.\nTERPENES\nSuggested profile: Myrcene, Caryophyllene, Limonene, and Pinene. Exact terpene composition requires batch-specific confirmation.	350	90	/assets/uploads/5eb92f24.webp	t	f	0	\N	2026-06-16 15:44:05.961222+00	/assets/uploads/992b2d3a.mp4	\N	\N	f	 PEYOTE GORILLA	BEST TIME\n\n🌅 Evening\n🌙 Nighttime\n\nDESCRIPTION\n\nMother Gorilla is a heavy-hitting indica-dominant hybrid known for its exceptional potency and deep body relaxation. Dense, frosty buds deliver a rich blend of earthy diesel, chocolate, and coffee flavors that linger long after every hit.\n\nThe experience begins with a wave of euphoria and mental calm before melting into a soothing full-body relaxation. Perfect for stress relief, evening sessions, movie nights, and unwinding after a long day.\n\nMother Gorilla offers the strength and balance cannabis enthusiasts look for when they want powerful effects without sacrificing flavor and quality.\n\nTERPENES\n\nCaryophyllene • Myrcene • Limonene\n\nLAUGH MORE. LIVE HIGHER.	EFFECTS\n\n😌 Relaxed\n😊 Euphoric\n💪 Powerful\n🌙 Sleepy	FLAVOR\n\n🍫 Dark Chocolate\n☕ Coffee\n🌲 Earthy Pine\n⛽ Diesel Finish\n\nAROMA\n\nA rich combination of earthy pine, roasted coffee, dark chocolate, and pungent diesel notes that create a bold and unforgettable aroma.	Indica Dominant Hybrid	0	\N	f	\N	f	t	\N	0	f	\N	\N	t
2614afab-6a9a-4f80-a305-095ec179e69c	SUPREME OREOZ	indica	30	\N	EFFECTS\n\n😌 Deep Relaxation\n😊 Euphoric\n🧠 Calm Mind\n💤 Body Melt\n✨ Happy Mood	FLAVOR\n\n🍪 Chocolate Cookies\n🍦 Vanilla Cream\n🍫 Sweet Cocoa\n⛽ Creamy Gas\n\nAROMA\n\nA rich dessert blend of chocolate cookies, sweet vanilla cream, cocoa, and subtle earthy gas with a smooth, slightly nutty finish.\n\nTERPENES\n\n• Caryophyllene\n• Limonene\n• Myrcene\n• Linalool	Supreme Oreoz is a premium indica-dominant hybrid built for lovers of rich dessert-style cultivars. Its dense, heavily frosted buds display deep green and purple tones beneath an impressive coating of sparkling trichomes.\n\nThe aroma combines chocolate cookies, creamy vanilla, sweet cocoa, and subtle earthy gas, creating a deep and luxurious dessert profile. The flavor is smooth and creamy, with cookie sweetness followed by a slightly gassy finish.\n\nSupreme Oreoz delivers an initial wave of pleasant euphoria followed by deep, comfortable relaxation. Its rich terpene profile and striking appearance make it an excellent choice for evening sessions and anyone looking for flavorful top-shelf flower.	350	200	/assets/uploads/e4a361d5.webp	f	f	0	\N	2026-08-09 14:21:47.092426+00	/assets/uploads/718904e0.mp4	\N	\N	f	SUPREME OREOZ	Supreme Oreoz is a premium indica-dominant hybrid built for lovers of rich dessert-style cultivars. Its dense, heavily frosted buds display deep green and purple tones beneath an impressive coating of sparkling trichomes.\n\nThe aroma combines chocolate cookies, creamy vanilla, sweet cocoa, and subtle earthy gas, creating a deep and luxurious dessert profile. The flavor is smooth and creamy, with cookie sweetness followed by a slightly gassy finish.\n\nSupreme Oreoz delivers an initial wave of pleasant euphoria followed by deep, comfortable relaxation. Its rich terpene profile and striking appearance make it an excellent choice for evening sessions and anyone looking for flavorful top-shelf flower.	EFFECTS\n\n😌 Deep Relaxation\n😊 Euphoric\n🧠 Calm Mind\n💤 Body Melt\n✨ Happy Mood	FLAVOR\n\n🍪 Chocolate Cookies\n🍦 Vanilla Cream\n🍫 Sweet Cocoa\n⛽ Creamy Gas\n\nAROMA\n\nA rich dessert blend of chocolate cookies, sweet vanilla cream, cocoa, and subtle earthy gas with a smooth, slightly nutty finish.\n\nTERPENES\n\n• Caryophyllene\n• Limonene\n• Myrcene\n• Linalool	Indica 	0	\N	f	\N	t	f	\N	0	f	\N	\N	t
8cf3fa00-294a-49f1-ad3a-e8511d22c5c6	TROPICANA CHERRY	sativa	27	\N	ЭФФЕКТЫ\n😊 Эйфория\n⚡ Бодрость\n🎨 Творческий настрой\n💬 Общительность\n😌 Мягкое расслабление	ВКУС\n🍒 Сладкая вишня\n🍊 Красный апельсин\n🍋 Цитрусовая цедра\n🍬 Фруктовые конфеты\n\nАРОМАТ\nНасыщенный фруктово-цитрусовый аромат сладкой вишни и красного апельсина со свежей цитрусовой цедрой, лёгкими цветочными и землистыми оттенками.\n\nТЕРПЕНЫ\n• Лимонен\n• Кариофиллен\n• Мирцен\n• Линалоол	ЛУЧШЕЕ ВРЕМЯ\n☀️ День\n🌤 После обеда\n\nЗАМЕТКА СОМЕЛЬЕ\nTropicana Cherry выделяется сочетанием сладкой вишни и ярких цитрусов. Красный апельсин и свежая цитрусовая цедра делают профиль особенно сочным и выразительным. Хороший дневной вариант для общения, творчества и активного отдыха.	350	100	/assets/uploads/365eee8d.webp	t	f	0	\N	2026-08-26 15:35:16.575284+00	/assets/uploads/46884afb.mp4	\N	\N	f	TROPICANA CHERRY	BEST TIME\n☀️ Daytime\n🌤 Afternoon\n\nSOMMELIER NOTE\nTropicana Cherry stands out for its combination of sweet cherry and vibrant citrus. Blood orange and fresh citrus zest give it an especially juicy and expressive profile, with an uplifting character well suited to socializing, creativity, and daytime activities.	EFFECTS\n😊 Euphoric\n⚡ Uplifting\n🎨 Creative\n💬 Social\n😌 Gently Relaxed	FLAVOR\n🍒 Sweet Cherry\n🍊 Blood Orange\n🍋 Citrus Zest\n🍬 Fruity Candy\n\nAROMA\nA vibrant fruity-citrus aroma combining sweet cherry and blood orange with fresh citrus zest and subtle floral and earthy undertones.\n\nTERPENES\n• Limonene\n• Caryophyllene\n• Myrcene\n• Linalool	Sativa	0	\N	f	\N	f	t	\N	0	f	\N	\N	t
2706a1a6-8f67-4c44-9551-e201ff3d3dd5	ZKITTLEZ × PERMANENT	hybrid	31	\N	    Effects: Euphoric • Creative • Focused • Relaxed	FLAVOR\n\n🌈 Tropical Candy\n🍬 Sweet Candy\n🍇 Ripe Berries\n🍊 Citrus Finish\n\nAROMA\n\nA rich blend of fruity candy, tropical sweetness, ripe berries, citrus zest, and subtle earthy gas notes.	BEST TIME\n\n🌤 Afternoon\n🌙 Evening\n\nTERPENES\n\n🍋 Limonene – Mood Booster, Stress Relief\n🌶 Caryophyllene – Relaxation, Body Comfort\n🌿 Myrcene – Calm, Deep Relaxation\n\nDESCRIPTION\n\nTop Zkittlez × Permanent is a premium balanced hybrid that combines the legendary candy sweetness of Zkittlez with the potency and complexity of Permanent Marker genetics.\n\nThis strain delivers an explosion of tropical candy flavors, sweet berries, and citrus notes, followed by a smooth creamy-gas finish. The smoke is flavorful, dense, and exceptionally aromatic, making it a favorite among connoisseurs.\n\nThe experience begins with a wave of happiness and mental uplift, enhancing creativity, focus, and positive energy. As the session progresses, a calming body relaxation settles in without overwhelming sedation, creating a perfectly balanced high.\n\nPerfect for social gatherings, gaming, creative projects, music sessions, and relaxing evenings.	350	100	/assets/uploads/fb19a237.webp	f	f	0	\N	2026-06-17 15:53:16.537522+00	/assets/uploads/c9118a76.mp4	\N	\N	f	 ZKITTLEZ × PERMANENT	BEST TIME\n\n🌤 Afternoon\n🌙 Evening\n\nTERPENES\n\n🍋 Limonene – Mood Booster, Stress Relief\n🌶 Caryophyllene – Relaxation, Body Comfort\n🌿 Myrcene – Calm, Deep Relaxation\n\nDESCRIPTION\n\nTop Zkittlez × Permanent is a premium balanced hybrid that combines the legendary candy sweetness of Zkittlez with the potency and complexity of Permanent Marker genetics.\n\nThis strain delivers an explosion of tropical candy flavors, sweet berries, and citrus notes, followed by a smooth creamy-gas finish. The smoke is flavorful, dense, and exceptionally aromatic, making it a favorite among connoisseurs.\n\nThe experience begins with a wave of happiness and mental uplift, enhancing creativity, focus, and positive energy. As the session progresses, a calming body relaxation settles in without overwhelming sedation, creating a perfectly balanced high.\n\nPerfect for social gatherings, gaming, creative projects, music sessions, and relaxing evenings.	    Effects: Euphoric • Creative • Focused • Relaxed	FLAVOR\n\n🌈 Tropical Candy\n🍬 Sweet Candy\n🍇 Ripe Berries\n🍊 Citrus Finish\n\nAROMA\n\nA rich blend of fruity candy, tropical sweetness, ripe berries, citrus zest, and subtle earthy gas notes.	Indica hybrid 	0	\N	f	\N	f	f	\N	0	f	\N	\N	t
811d93b9-2f80-4004-8ae2-39585046a03e	BLACKBERRY	hybrid	28	\N	EFFECTS\n😌 Relaxed\n😊 Euphoric\n💭 Happy\n🌙 Calm	FLAVOR\n🫐 Blackberry\n🍇 Sweet Berries\n🍬 Candy\n🌲 Earthy Pine\n\nAROMA\nA rich blend of ripe blackberries, sweet forest berries, earthy undertones, and subtle hints of fresh pine.	BEST TIME\n🌆 Evening\n🌙 Nighttime\n\nTERPENES\nMyrcene • Caryophyllene • Limonene\n\nDESCRIPTION\n\nBlackberry is a flavorful indica-dominant hybrid celebrated for its deep berry profile and smooth relaxing effects. Bursting with notes of ripe blackberries and sweet wild berries, this strain delivers a rich, fruity smoke balanced by earthy and piney undertones.\n\nThe experience begins with a gentle wave of euphoria that melts into full-body relaxation, making Blackberry an excellent choice for unwinding after a long day. Perfect for quiet evenings, movies, music, socializing, or simply enjoying a peaceful state of mind.\n\n🫐 SWEET BERRIES. DEEP RELAXATION.\n\nBALANCE\nIndica 60% | Sativa 40%	350	100	/assets/uploads/2d4c6f9f.webp	f	f	0	\N	2026-06-17 15:58:27.857012+00	/assets/uploads/25a4547e.mp4	\N	\N	f	BLACKBERRY	BEST TIME\n🌆 Evening\n🌙 Nighttime\n\nTERPENES\nMyrcene • Caryophyllene • Limonene\n\nDESCRIPTION\n\nBlackberry is a flavorful indica-dominant hybrid celebrated for its deep berry profile and smooth relaxing effects. Bursting with notes of ripe blackberries and sweet wild berries, this strain delivers a rich, fruity smoke balanced by earthy and piney undertones.\n\nThe experience begins with a gentle wave of euphoria that melts into full-body relaxation, making Blackberry an excellent choice for unwinding after a long day. Perfect for quiet evenings, movies, music, socializing, or simply enjoying a peaceful state of mind.\n\n🫐 SWEET BERRIES. DEEP RELAXATION.\n\nBALANCE\nIndica 60% | Sativa 40%	EFFECTS\n😌 Relaxed\n😊 Euphoric\n💭 Happy\n🌙 Calm	FLAVOR\n🫐 Blackberry\n🍇 Sweet Berries\n🍬 Candy\n🌲 Earthy Pine\n\nAROMA\nA rich blend of ripe blackberries, sweet forest berries, earthy undertones, and subtle hints of fresh pine.	BALANCE Indica 60% | Sativa 40%	0	\N	f	\N	f	f	\N	0	f	\N	\N	t
2258af62-1df1-4b33-ada3-d07a66f3edeb	SHERBET TANK	sativa	31	\N	EFFECTS\n\n⚡ Energetic\n😊 Euphoric\n💡 Creative\n🎯 Focused	FLAVOR\n\n🍦 Creamy Sherbet\n🍊 Sweet Citrus\n🍓 Mixed Berries\n⛽ Gassy Finish\n\nAROMA\n\nA vibrant blend of sweet sherbet, citrus zest, ripe berries, and subtle fuel undertones.	BEST TIME\n\n☀️ Daytime\n🌤 Afternoon\n\nTERPENES\n\nLimonene • Caryophyllene • Myrcene\n\nDESCRIPTION\n\nSherbet Tank is a flavorful sativa-dominant hybrid that combines sweet dessert-like sherbet notes with bright citrus and fruity flavors. Behind its smooth and creamy taste lies an uplifting, energetic experience designed for active days and positive vibes.\n\nExpect a fast mood boost, enhanced creativity, and clear-headed focus, making Sherbet Tank ideal for social gatherings, beach days, creative projects, and daytime adventures.\n\nLAUGH MORE. LIVE HIGHER.	350	100	/assets/uploads/071ecd0c.webp	f	f	0	\N	2026-06-18 14:18:40.226653+00	/assets/uploads/5991ac57.mp4	\N	\N	f	SHERBET TANK	BEST TIME\n\n☀️ Daytime\n🌤 Afternoon\n\nTERPENES\n\nLimonene • Caryophyllene • Myrcene\n\nDESCRIPTION\n\nSherbet Tank is a flavorful sativa-dominant hybrid that combines sweet dessert-like sherbet notes with bright citrus and fruity flavors. Behind its smooth and creamy taste lies an uplifting, energetic experience designed for active days and positive vibes.\n\nExpect a fast mood boost, enhanced creativity, and clear-headed focus, making Sherbet Tank ideal for social gatherings, beach days, creative projects, and daytime adventures.\n\nLAUGH MORE. LIVE HIGHER.	EFFECTS\n\n⚡ Energetic\n😊 Euphoric\n💡 Creative\n🎯 Focused	FLAVOR\n\n🍦 Creamy Sherbet\n🍊 Sweet Citrus\n🍓 Mixed Berries\n⛽ Gassy Finish\n\nAROMA\n\nA vibrant blend of sweet sherbet, citrus zest, ripe berries, and subtle fuel undertones.	Sativa 	0	\N	f	\N	f	f	\N	0	f	\N	\N	t
d82bc404-409c-4442-925b-0f976d3de611	MILKY WAY	indica	28	\N	EFFECTS\n😌 Relaxed • 😊 Euphoric • 💤 Calm • 💭 Happy	FLAVOR\n🥛 Vanilla Cream • 🍪 Cookies • 🍫 Chocolate • 🌰 Nuts\n\nAROMA\nCreamy vanilla, chocolate cookies, roasted nuts, and light earthy sweetness.\n\nTERPENES\nMyrcene • Linalool • Caryophyllene	Milky Way is a luxurious dessert-style indica featuring creamy vanilla, chocolate cookies, and nutty sweetness. Dense frosty buds provide a smooth, calming experience ideal for evenings and relaxing nights.	350	100	/assets/uploads/94c25eed.webp	t	f	0	\N	2026-07-27 16:44:57.544402+00	/assets/uploads/ce325dca.mp4	\N	\N	f	MILKY WAY	Milky Way is a luxurious dessert-style indica featuring creamy vanilla, chocolate cookies, and nutty sweetness. Dense frosty buds provide a smooth, calming experience ideal for evenings and relaxing nights.	EFFECTS\n😌 Relaxed • 😊 Euphoric • 💤 Calm • 💭 Happy	FLAVOR\n🥛 Vanilla Cream • 🍪 Cookies • 🍫 Chocolate • 🌰 Nuts\n\nAROMA\nCreamy vanilla, chocolate cookies, roasted nuts, and light earthy sweetness.\n\nTERPENES\nMyrcene • Linalool • Caryophyllene	Indica	40	\N	f	\N	f	f	\N	0	t	\N	\N	t
2c5bfa4b-5a55-49c6-8948-43ca618aa517	GUSHER × MAITAI	hybrid	30	\N	AROMA\nA luxurious fusion of tropical fruit, juicy citrus, sweet grapes, creamy gelato, and subtle earthy gas with a smooth exotic finish.\n\nTERPENES\n• Limonene\n• Caryophyllene\n• Myrcene\n• Ocimene\n\nEFFECTS\n😊 Euphoric\n🌴 Relaxed\n🎨 Creative\n💬 Social\n✨ Balanced High\n\nBEST TIME\n🌤 Afternoon\n🌆 Evening	AROMA\nA luxurious fusion of tropical fruit, juicy citrus, sweet grapes, creamy gelato, and subtle earthy gas with a smooth exotic finish.\n\nTERPENES\n• Limonene\n• Caryophyllene\n• Myrcene\n• Ocimene\n\nEFFECTS\n😊 Euphoric\n🌴 Relaxed\n🎨 Creative\n💬 Social\n✨ Balanced High\n\nBEST TIME\n🌤 Afternoon\n🌆 Evening	TYPE\nBalanced Hybrid\n\nTHC\n25–31%	350	100	/assets/uploads/51d4882e.webp	f	f	0	\N	2026-07-10 12:41:02.874439+00	/assets/uploads/44069757.mp4	\N	\N	f	GUSHER × MAITAI	TYPE\nBalanced Hybrid\n\nTHC\n25–31%	AROMA\nA luxurious fusion of tropical fruit, juicy citrus, sweet grapes, creamy gelato, and subtle earthy gas with a smooth exotic finish.\n\nTERPENES\n• Limonene\n• Caryophyllene\n• Myrcene\n• Ocimene\n\nEFFECTS\n😊 Euphoric\n🌴 Relaxed\n🎨 Creative\n💬 Social\n✨ Balanced High\n\nBEST TIME\n🌤 Afternoon\n🌆 Evening	AROMA\nA luxurious fusion of tropical fruit, juicy citrus, sweet grapes, creamy gelato, and subtle earthy gas with a smooth exotic finish.\n\nTERPENES\n• Limonene\n• Caryophyllene\n• Myrcene\n• Ocimene\n\nEFFECTS\n😊 Euphoric\n🌴 Relaxed\n🎨 Creative\n💬 Social\n✨ Balanced High\n\nBEST TIME\n🌤 Afternoon\n🌆 Evening	Hybrid 	0	350	f	\N	f	t	\N	0	f	\N	\N	t
d4f559cb-8081-44c4-aa86-dd06812dc429	MIDNIGHT DELIGHT	indica	29	\N	EFFECTS\n\n🌌 Deep Relaxation\n😊 Euphoric\n🧠 Calm & Clear Mind\n💤 Body Melt\n😌 Stress Relief	FLAVOR\n\n🌙 Sweet Berry\n🍇 Grape Candy\n🍪 Creamy Cookies\n🌲 Earthy Pine Finish\n\nAROMA\n\nRich notes of ripe berries and sweet grapes blend with creamy cookie dough, subtle vanilla, fresh pine, and a hint of earthy spice.\n\nTERPENES\n\n* Myrcene\n* Caryophyllene\n* Limonene\n* Linalool	Midnight Delight is a premium indica-dominant hybrid crafted for those who appreciate rich dessert-inspired flavors and a smooth, relaxing experience. Dense, frosty buds showcase deep green tones with vibrant purple accents and a generous layer of sparkling trichomes.\n\nIts terpene profile combines sweet berries, grape candy, creamy cookies, and subtle pine into a luxurious aroma that lingers long after the jar is opened. Perfect for winding down after a long day, Midnight Delight delivers a calm, comfortable atmosphere while preserving a pleasant sense of clarity.\n\nA favorite among lovers of flavorful evening cultivars, this strain stands out for its striking appearance, complex aroma, and premium-quality flower.	350	100	/assets/uploads/654cd65c.webp	f	f	0	\N	2026-07-15 11:18:23.145929+00	/assets/uploads/ef93537d.mp4	\N	\N	f	MIDNIGHT DELIGHT	Midnight Delight is a premium indica-dominant hybrid crafted for those who appreciate rich dessert-inspired flavors and a smooth, relaxing experience. Dense, frosty buds showcase deep green tones with vibrant purple accents and a generous layer of sparkling trichomes.\n\nIts terpene profile combines sweet berries, grape candy, creamy cookies, and subtle pine into a luxurious aroma that lingers long after the jar is opened. Perfect for winding down after a long day, Midnight Delight delivers a calm, comfortable atmosphere while preserving a pleasant sense of clarity.\n\nA favorite among lovers of flavorful evening cultivars, this strain stands out for its striking appearance, complex aroma, and premium-quality flower.	EFFECTS\n\n🌌 Deep Relaxation\n😊 Euphoric\n🧠 Calm & Clear Mind\n💤 Body Melt\n😌 Stress Relief	FLAVOR\n\n🌙 Sweet Berry\n🍇 Grape Candy\n🍪 Creamy Cookies\n🌲 Earthy Pine Finish\n\nAROMA\n\nRich notes of ripe berries and sweet grapes blend with creamy cookie dough, subtle vanilla, fresh pine, and a hint of earthy spice.\n\nTERPENES\n\n* Myrcene\n* Caryophyllene\n* Limonene\n* Linalool	Indica 	0	\N	f	\N	f	t	\N	0	f	\N	\N	t
4c96e981-7da6-41e3-8770-0826c1e02391	BLUE NERDS	hybrid	26	\N	EFFECTS\n😊 Euphoric • 🎨 Creative • 💬 Social • 😌 Relaxed	FLAVOR\n🫐 Blueberry • 🍇 Grape Candy • 🍬 Sweet Candy • 🍋 Citrus\n\nAROMA\nSweet blue berries, grape candy, citrus zest, and creamy candy notes.\n\nTERPENES\nMyrcene • Limonene • Caryophyllene	Blue Nerds is a premium balanced hybrid bursting with sweet berry candy flavors and vibrant fruity aromas. Expect a smooth smoke with uplifting euphoria, creativity, and a mellow relaxing finish that’s perfect for social sessions or unwinding after a productive day.	350	100	/assets/uploads/1b5695ec.webp	f	f	0	\N	2026-07-27 16:51:52.849103+00	/assets/uploads/b16ddab8.mp4	\N	\N	f	BLUE NERDS	Blue Nerds is a premium balanced hybrid bursting with sweet berry candy flavors and vibrant fruity aromas. Expect a smooth smoke with uplifting euphoria, creativity, and a mellow relaxing finish that’s perfect for social sessions or unwinding after a productive day.	EFFECTS\n😊 Euphoric • 🎨 Creative • 💬 Social • 😌 Relaxed	FLAVOR\n🫐 Blueberry • 🍇 Grape Candy • 🍬 Sweet Candy • 🍋 Citrus\n\nAROMA\nSweet blue berries, grape candy, citrus zest, and creamy candy notes.\n\nTERPENES\nMyrcene • Limonene • Caryophyllene	Hybrid 	10	\N	f	\N	t	f	\N	0	t	\N	\N	t
d2f7b7b2-9a86-45a9-9001-a630661b9908	JELLY FROSTBITE	indica	26	\N	EFFECTS\n\n😌 Deep Relaxation\n😊 Euphoric\n🧠 Calm & Happy\n🌙 Peaceful\n💤 Smooth Evening Finish	FLAVOR\n\n🍇 Grape Jelly\n🫐 Berry Candy\n🍦 Sweet Cream\n❄️ Frosty Finish\n\nAROMA\n\nA dessert-inspired aroma of grape jelly, wild berries, creamy vanilla, sweet candy, and cool earthy notes with a frosty finish.\n\nTERPENES\n\n* Myrcene\n* Caryophyllene\n* Limonene\n* Linalool\n* Humulene	Jelly Frostbite is a premium indica-dominant hybrid known for its striking appearance and rich dessert-inspired terpene profile. Thick, frosty flowers shimmer with crystal trichomes while deep purple hues and vibrant orange pistils create exceptional visual appeal.\n\nIts flavor blends grape jelly, berry candy, creamy vanilla, and sweet confectionery notes with a refreshing icy finish that gives the cultivar its signature character.\n\nLoved for its beautiful bag appeal and luxurious flavor profile, Jelly Frostbite stands out as a premium cultivar crafted for enthusiasts who appreciate rich aromas and visually stunning flowers.	350	100	/assets/uploads/e87c5c9a.webp	f	f	0	\N	2026-07-15 11:14:22.397565+00	/assets/uploads/f260092a.mp4	\N	\N	f	JELLY FROSTBITE	Jelly Frostbite is a premium indica-dominant hybrid known for its striking appearance and rich dessert-inspired terpene profile. Thick, frosty flowers shimmer with crystal trichomes while deep purple hues and vibrant orange pistils create exceptional visual appeal.\n\nIts flavor blends grape jelly, berry candy, creamy vanilla, and sweet confectionery notes with a refreshing icy finish that gives the cultivar its signature character.\n\nLoved for its beautiful bag appeal and luxurious flavor profile, Jelly Frostbite stands out as a premium cultivar crafted for enthusiasts who appreciate rich aromas and visually stunning flowers.	EFFECTS\n\n😌 Deep Relaxation\n😊 Euphoric\n🧠 Calm & Happy\n🌙 Peaceful\n💤 Smooth Evening Finish	FLAVOR\n\n🍇 Grape Jelly\n🫐 Berry Candy\n🍦 Sweet Cream\n❄️ Frosty Finish\n\nAROMA\n\nA dessert-inspired aroma of grape jelly, wild berries, creamy vanilla, sweet candy, and cool earthy notes with a frosty finish.\n\nTERPENES\n\n* Myrcene\n* Caryophyllene\n* Limonene\n* Linalool\n* Humulene	Indica 	0	\N	f	\N	f	f	\N	0	f	\N	\N	t
2f2c7afd-3a84-4112-ae3c-c82271db5163	🍍 PINEAPPLE EXPRESS	sativa	29	\N	EFFECTS\n\n⚡ Energetic\n😊 Euphoric\n🎯 Focused\n🎨 Creative	FLAVOR\n\n🍍 Fresh Pineapple\n🍋 Citrus\n🥭 Tropical Fruit\n🌿 Herbal Finish\n\nAROMA\n\nA vibrant tropical aroma of ripe pineapple, citrus zest, juicy mango, and fresh herbal notes with a hint of pine.\n\nTERPENES\n\n• Limonene\n• Terpinolene\n• Caryophyllene\n• Pinene	Pineapple Express is a legendary sativa-dominant hybrid famous for its tropical flavor and uplifting daytime effects. Dense, resin-coated flowers burst with aromas of fresh pineapple, citrus, and exotic fruit.\n\nThe experience begins with an energetic cerebral rush that boosts creativity, focus, and motivation while keeping the mood light and positive. An ideal companion for outdoor adventures, work, social gatherings, or simply enjoying a productive day.	350	100	/assets/uploads/f705893b.webp	f	f	0	\N	2026-07-27 16:41:04.405011+00	/assets/uploads/e74744c9.mp4	\N	\N	f	🍍 PINEAPPLE EXPRESS	Pineapple Express is a legendary sativa-dominant hybrid famous for its tropical flavor and uplifting daytime effects. Dense, resin-coated flowers burst with aromas of fresh pineapple, citrus, and exotic fruit.\n\nThe experience begins with an energetic cerebral rush that boosts creativity, focus, and motivation while keeping the mood light and positive. An ideal companion for outdoor adventures, work, social gatherings, or simply enjoying a productive day.	EFFECTS\n\n⚡ Energetic\n😊 Euphoric\n🎯 Focused\n🎨 Creative	FLAVOR\n\n🍍 Fresh Pineapple\n🍋 Citrus\n🥭 Tropical Fruit\n🌿 Herbal Finish\n\nAROMA\n\nA vibrant tropical aroma of ripe pineapple, citrus zest, juicy mango, and fresh herbal notes with a hint of pine.\n\nTERPENES\n\n• Limonene\n• Terpinolene\n• Caryophyllene\n• Pinene	Sativa	0	\N	f	\N	f	f	\N	0	f	\N	\N	t
a0bbb056-dc44-4b3f-bc87-f0756fb0cf48	SNOW CAP X MIMOSA	sativa	25	\N	ЭФФЕКТЫ\n⚡ Бодрость\n😊 Эйфория\n🎯 Концентрация\n🎨 Творческий настрой\n✨ Хорошее настроение	ВКУС\n🍊 Сочный апельсин\n🍋 Цитрусовая цедра\n🍍 Тропические фрукты\n🌲 Свежая хвоя\n\nАРОМАТ\nСвежий цитрусово-тропический аромат с яркими нотами апельсина и лимонной цедры. На фоне раскрываются сладкие фрукты, хвоя и лёгкие землисто-травянистые оттенки.\n\nТЕРПЕНЫ\n• Лимонен\n• Пинен\n• Мирцен\n• Кариофиллен	ЛУЧШЕЕ ВРЕМЯ\n☀️ День\n🌤 После обеда\n\nЗАМЕТКА СОМЕЛЬЕ\nSnow Cap X Mimosa сочетает свежий хвойный характер Snow Cap с ярким цитрусово-фруктовым профилем Mimosa. Апельсин и лимонная цедра выходят на первый план, а хвойные и травянистые оттенки добавляют глубины. Яркий и свежий профиль для активного дня и творческого настроения.	350	200	/assets/uploads/743b3650.webp	f	f	0	\N	2026-08-26 15:55:29.29525+00	/assets/uploads/68ffc09e.mp4	\N	\N	f	SNOW CAP X MIMOSA 	FLAVOR\n🍊 Juicy Orange\n🍋 Citrus Zest\n🍍 Tropical Fruit\n🌲 Fresh Pine\n\nAROMA\nA fresh citrus-tropical aroma led by juicy orange and lemon zest, followed by sweet fruit, pine, and subtle earthy-herbal undertones.\n\nTERPENES\n• Limonene\n• Pinene\n• Myrcene\n• Caryophyllene	EFFECTS\n⚡ Energetic\n😊 Euphoric\n🎯 Focused\n🎨 Creative\n✨ Uplifting	BEST TIME\n☀️ Daytime\n🌤 Afternoon\n\nSOMMELIER NOTE\nSnow Cap X Mimosa combines the fresh pine character of Snow Cap with Mimosa’s vibrant citrus-fruit profile. Orange and lemon zest lead the experience, while pine and herbal nuances add extra depth. A bright, fresh profile suited to active days and creative sessions.	Sativa 	0	\N	f	\N	f	t	\N	0	f	\N	\N	t
580bd7da-735f-42c3-9eb7-db1c144e1973	Red Oreo	indica	28	\N	EFFECTS\n\n😌 Deep Relaxation\n😊 Happy\n💤 Body Melt\n🌙 Calm	FLAVOR\n\n🍓 Strawberry\n🍪 Oreo Cookies\n🍫 Chocolate Cream\n🍦 Vanilla\n\nAROMA\n\nSweet strawberries blend with creamy vanilla, chocolate cookies, and rich dessert notes.\n\nTERPENES\n\n• Myrcene\n• Caryophyllene\n• Linalool\n• Limonene	Red Oreo is a premium indica-dominant dessert hybrid with a luxurious profile of strawberries, creamy vanilla, and chocolate cookies. Dense frosty flowers deliver a smooth, flavorful smoke and a deeply relaxing evening experience.\n\nPerfect for movies, music, gaming, or simply unwinding after a long day.	350	100	/assets/uploads/14b1fb2c.webp	f	f	0	\N	2026-07-27 16:37:56.789996+00	/assets/uploads/25a1e9fa.mp4	\N	\N	f	Red Oreo	Red Oreo is a premium indica-dominant dessert hybrid with a luxurious profile of strawberries, creamy vanilla, and chocolate cookies. Dense frosty flowers deliver a smooth, flavorful smoke and a deeply relaxing evening experience.\n\nPerfect for movies, music, gaming, or simply unwinding after a long day.	EFFECTS\n\n😌 Deep Relaxation\n😊 Happy\n💤 Body Melt\n🌙 Calm	FLAVOR\n\n🍓 Strawberry\n🍪 Oreo Cookies\n🍫 Chocolate Cream\n🍦 Vanilla\n\nAROMA\n\nSweet strawberries blend with creamy vanilla, chocolate cookies, and rich dessert notes.\n\nTERPENES\n\n• Myrcene\n• Caryophyllene\n• Linalool\n• Limonene	Indica	0	\N	f	\N	f	f	\N	0	f	\N	\N	t
\.


--
-- Data for Name: tea_products; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.tea_products (id, name, subcategory, description, price, stock, image_url, video_url, is_available, created_at, updated_at, name_en, description_en, subcategory_en, garden_eligible) FROM stdin;
tea-black-assam	Чёрный Ассам	black	Крепкий индийский чёрный чай с солодовыми нотами.	160	50	/assets/tea/placeholder.svg	\N	t	2026-05-18 07:53:55.851013	2026-05-18 07:53:55.851013	Black Assam	Strong Indian black tea with malty notes.	Black Tea	t
tea-herbal-chamomile	Ромашковый	herbal	Расслабляющий травяной настой ромашки — без кофеина.	140	40	/assets/tea/placeholder.svg	\N	t	2026-05-18 07:53:55.851013	2026-05-18 07:53:55.851013	Chamomile	Relaxing chamomile herbal infusion — caffeine-free.	Herbal Tea	t
tea-oolong-tieguanyin	Улун Те Гуань Инь	oolong	Полуферментированный китайский улун — цветочный аромат.	220	30	/assets/tea/placeholder.svg	\N	t	2026-05-18 07:53:55.851013	2026-05-18 07:53:55.851013	Tie Guan Yin	Semi-fermented Chinese oolong — floral aroma.	Oolong Tea	t
tea-puer-shu	Шу Пуэр	puer	Выдержанный землистый пуэр — глубокий насыщенный вкус.	250	25	/assets/tea/placeholder.svg	\N	t	2026-05-18 07:53:55.851013	2026-05-18 07:53:55.851013	Shu Puer	Aged earthy puer — deep, rich flavor.	Pu-er Tea	t
tea-rooibos	Ройбуш	other	Южноафриканский напиток из ройбуша — мягкий, без кофеина.	170	40	/assets/tea/placeholder.svg	\N	t	2026-05-18 07:53:55.851013	2026-05-18 07:53:55.851013	Rooibos	South African rooibos — gentle, caffeine-free.	Other	t
tea-green-sencha	Зелёный Сенча	green	Японский классический зелёный чай — свежий травяной вкус.	250	500	/assets/tea/placeholder.svg	\N	t	2026-05-18 07:53:55.851013	2026-05-18 07:53:55.851013	Green Sencha	Classic Japanese green tea — fresh herbal taste.	Green Tea	t
d9323943-9ce3-4519-a397-4b4e4fa30b16	Cola -zero	Газировка	Cola 	50	12	/assets/uploads/be5af69f.webp	\N	t	2026-06-21 11:20:01.502229	2026-06-21 11:20:01.502229	\N	\N	Soda	t
fcb9682a-6ace-4788-961a-30b39958544f	Fanta strawberry	Газировка	Fanta strawberry 	50	1	/assets/uploads/da1f759e.webp	\N	t	2026-06-21 11:25:27.521482	2026-06-21 11:25:27.521482	\N	\N	Soda	t
8f2464d3-9c9d-46fc-94c3-cd16017a87b9	Milk shake vanilla	green		150	10	/assets/uploads/3336179f.webp	\N	t	2026-06-21 15:49:46.130951	2026-06-21 15:49:46.130951	\N	\N	Milkshake 	t
ce896fc2-e647-4664-8250-5b1177c860dc	Milk shake coconut	green		150	10	/assets/uploads/f3bd54cf.webp	\N	t	2026-06-21 15:50:50.102191	2026-06-21 15:50:50.102191	\N	\N	Milkshake 	t
262b738b-a38a-40d6-beee-aefcf03870ca	Milk shake strawberry 🍓	green		150	10	/assets/uploads/fad4979a.webp	\N	t	2026-06-21 15:47:15.657402	2026-06-21 15:47:15.657402	\N	\N	Milkshake 	t
87aac850-6dd2-46c1-bde0-d5d4297fc219	Milk shake chocolate	green		150	10	/assets/uploads/ee3e1fee.webp	\N	t	2026-06-21 15:50:16.932092	2026-06-21 15:50:16.932092	\N	\N	Milkshake 	t
ee1a8c67-dc54-4f13-af8b-df38cd669bc1	Latte	Кофе		120	10	/assets/uploads/b0cd2933.webp	\N	t	2026-06-21 16:24:37.306097	2026-06-21 16:24:37.306097	\N	\N	Coffee	t
ee422b0d-910c-4b4c-bd6c-9607b0422577	Thai Tea	Кофе		100	10	/assets/uploads/a9b393f4.webp	\N	t	2026-06-21 16:28:43.909272	2026-06-21 16:28:43.909272	\N	\N	Coffee	t
304f6b90-e75f-4d09-824f-535bd8cabfca	Americano coffee	Кофе		100	10	/assets/uploads/5f9a0009.webp	\N	t	2026-06-21 16:25:12.305281	2026-06-21 16:25:12.305281	\N	\N	Coffee	t
c6a04074-eed0-4cce-978b-8da5571b9be9	Dr Pepper	Газировка	Dr Pepper 	130	6	/assets/uploads/88804369.webp	\N	t	2026-06-21 11:39:20.765146	2026-06-21 11:39:20.765146	\N	\N	Soda	t
7d82149e-a6c1-4c00-9521-b626c897239c	Fanta	Газировка	Fanta	50	8	/assets/uploads/69a66c8a.webp	\N	t	2026-06-21 11:26:36.051003	2026-06-21 11:26:36.051003	\N	\N	Soda	t
3d5134b6-1968-491c-8b52-cbfa2b0578b7	Fanta fruit	Газировка	Fanta 	50	8	/assets/uploads/ba4bd761.webp	\N	t	2026-06-21 11:21:35.866141	2026-06-21 11:21:35.866141	\N	\N	Soda	t
e9b0ece3-df92-47e7-ba9a-1c4ad5e4030c	Human ist tamarind	Лимонад	Tamarind Drink – a refreshing beverage with a unique sweet and tangy flavor, made from natural tamarind.	150	5	/assets/uploads/b073a9a9.webp	\N	t	2026-06-20 18:42:19.293423	2026-06-20 18:42:19.293423	\N	Tamarind Drink – a refreshing beverage with a unique sweet and tangy flavor, made from natural tamarind.	Lemonade	t
d09433de-9844-4846-ae83-8f5f71b3d36b	Human ist blue lotus pepper	Лимонад	Blue Lotus Pepper Drink – a unique herbal beverage combining delicate blue lotus floral notes with a subtle spicy pepper kick for a refreshing and bold taste.	150	3	/assets/uploads/6acfd649.webp	\N	t	2026-06-20 18:44:32.481812	2026-06-20 18:44:32.481812	\N	Blue Lotus Pepper Drink – a unique herbal beverage combining delicate blue lotus floral notes with a subtle spicy pepper kick for a refreshing and bold taste.	Lemonade	t
075cd274-7b86-4a79-843c-939de30d078a	Human ist blu lotus lemon	Лимонад	Blue Lotus Lemon Drink – a refreshing herbal beverage with delicate floral notes of blue lotus blended with bright, zesty lemon flavor.	150	4	/assets/uploads/308e0f1f.webp	\N	t	2026-06-20 18:46:35.262027	2026-06-20 18:46:35.262027	\N	Blue Lotus Lemon Drink – a refreshing herbal beverage with delicate floral notes of blue lotus blended with bright, zesty lemon flavor.	Lemonade	t
c0d0a1ce-77d1-4060-be8c-bb541d46e94d	Human ist Organic Mango Drink	Лимонад	Organic Mango Juice Drink – a refreshing Organic Mango Drink  beverage made from organically grown mangoes, with a naturally sweet and tropical flavor.	150	3	/assets/uploads/beb8eb0d.webp	\N	t	2026-06-20 18:26:46.732825	2026-06-20 18:26:46.732825	\N	Organic Mango Juice Drink – a refreshing Organic Mango Drink  beverage made from organically grown mangoes, with a naturally sweet and tropical flavor.\n	Lemonade	t
376635e7-db37-41fc-af9d-dd07cac02e37	Human ist passion fruit	Лимонад	Passion Fruit Drink – a refreshing tropical beverage with the exotic sweet and tangy taste of passion fruit.	150	4	/assets/uploads/b2083b7b.webp	\N	t	2026-06-20 18:40:25.489412	2026-06-20 18:40:25.489412	\N	Passion Fruit Drink – a refreshing tropical beverage with the exotic sweet and tangy taste of passion fruit.	Lemonade	t
562910a6-6f8b-4784-abc7-28cc356301ce	Human ist vegan organic	Лимонад	Vegan Organic Drink – a refreshing beverage made from 100% plant-based, organically sourced ingredients, with a clean and natural taste.	150	5	/assets/uploads/04f98865.webp	\N	t	2026-06-20 18:51:50.340428	2026-06-20 18:51:50.340428	\N	Vegan Organic Drink – a refreshing beverage made from 100% plant-based, organically sourced ingredients, with a clean and natural taste.	Lemonade	t
d6a1b57e-7145-49eb-a94b-298db7243056	Lipton peach ice	Газировка	Tea	50	20	/assets/uploads/1dd435f0.webp	\N	t	2026-06-21 11:36:46.027407	2026-06-21 11:36:46.027407	\N	\N	Soda	t
103bec79-7c21-449b-a2ee-77637ddd3b1b	Green tea	Кофе		100	10	/assets/uploads/a689eaf1.webp	\N	t	2026-06-21 16:29:13.058967	2026-06-21 16:29:13.058967	\N	\N	Coffee	t
d0cb9853-e34f-4234-9891-df5d6702dfe2	Mountain Dew	Газировка	Mountain Dew 	120	20	/assets/uploads/cf1fbab9.webp	\N	t	2026-06-21 11:22:29.594671	2026-06-21 11:22:29.594671	\N	\N	Soda	t
e19a6307-cfb9-41a2-aa60-8d494007f893	🍋 Kush Soda — Lemonade Edition	Лимонад	⚠️ Contains 5% THC. For adult consumers only.\n\nKush Soda Lemonade is a refreshing beverage featuring a bright lemon flavor, balanced citrus tartness, and a smooth aromatic profile. Its crisp lemonade character delivers a clean and refreshing experience with every sip.\n\n🍋 Fresh lemon flavor\n✨ Contains 5% THC\n❄️ Best served ice cold\n🌿 Crisp and refreshing citrus profile\n🥤 Perfect for relaxing and social occasions\n\nFlavor Profile: Lemonade • Citrus • Sweet & Tangy • Refreshing Finish.	200	10	/assets/uploads/1aa924ee.webp	\N	t	2026-06-21 16:27:21.665498	2026-06-21 16:27:21.665498	\N	\N	Lemonade	t
3266afd6-efdf-4a05-8632-9a838e129e49	Kush soda apple	Лимонад	⚠️ Contains 5% THC. For adult consumers only.\n\nKush Soda Apple is a refreshing beverage featuring the crisp taste of green apple with subtle herbal notes. With 5% THC content, it offers a unique flavor experience and is best enjoyed in a relaxed setting.\n\n🍏 Crisp green apple flavor\n🌿 Fresh herbal undertones\n✨ Contains 5% THC\n❄️ Best served chilled\n\nFlavor Profile: Green Apple • Herbal Notes • Light Citrus • Refreshing Finish.	200	10	/assets/uploads/c2a78f3c.webp	\N	t	2026-06-21 16:25:56.323847	2026-06-21 16:25:56.323847	\N	\N	Lemonade	t
18428a26-eba0-4e2c-a73f-1758963fc2d6	Coca-Cola	Газировка	Coca-Cola Classic – The world’s favorite sparkling soft drink with a crisp, refreshing taste. Served in a convenient aluminum can, perfect for enjoying anytime, anywhere.	50	20	/assets/uploads/f10696ba.webp	\N	t	2026-06-21 10:24:11.818262	2026-06-21 10:24:11.818262	\N	Coca-Cola Classic – The world’s favorite sparkling soft drink with a crisp, refreshing taste. Served in a convenient aluminum can, perfect for enjoying anytime, anywhere.	Soda	t
\.


--
-- Data for Name: tea_sets; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.tea_sets (id, name, description, description_localized, icon, items, total_price, discount_percent, is_available, image_url, created_at, updated_at, name_en, description_en, video_url, garden_eligible) FROM stdin;
42ad1171-ee7c-48a5-867f-ab5915f43ffd	🥜 New at WoodyWeedPecker — Snickers Cake!	The perfect combo for your chill session.\n\n🍰 Snickers Cake — 250 THB\n☕ Any coffee\n🌿 Your favorite joint\n\nCoffee + Cake + Joint = 700 THB\n\nA rich dessert, freshly brewed coffee, and premium flower—the perfect recipe for a relaxing evening.\n\n📍Visit WoodyWeedPecker and treat yourself to our newest combo.	{}		{}	700	1	f	/assets/uploads/b06d7b3d.webp	2026-07-19 17:01:29.076478	2026-07-19 17:01:29.076478	🥜 New at WoodyWeedPecker — Snickers Cake!	The perfect combo for your chill session.\n\n🍰 Snickers Cake — 250 THB\n☕ Any coffee\n🌿 Your favorite joint\n\nCoffee + Cake + Joint = 700 THB\n\nA rich dessert, freshly brewed coffee, and premium flower—the perfect recipe for a relaxing evening.\n\n📍Visit WoodyWeedPecker and treat yourself to our newest combo.	\N	t
\.


--
-- Data for Name: tech_nodes; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.tech_nodes (id, name, description, category, icon, status, xp_required, xp_reward, dependencies, unlocks, features, estimated_hours, priority) FROM stdin;
commerce-dynamic-pricing	Динамическое ценообразование	Умные цены на основе спроса	commerce	💹	locked	1200	600	{ai-prediction}	{}	{demand_pricing,time_discounts,personalized_offers}	16	4
analytics-dashboard	Аналитика продаж	Дашборд с метриками и графиками	analytics	📈	locked	600	450	{core-admin,wasm-charts}	{analytics-user,ai-prediction}	{sales_metrics,revenue_charts,top_products}	16	2
analytics-user	Аналитика пользователей	Поведение и сегментация клиентов	analytics	👥	locked	700	400	{analytics-dashboard,core-orders}	{analytics-ab}	{user_segments,cohort_analysis,ltv_calculation}	12	3
analytics-ab	A/B Тестирование	Эксперименты и оптимизация	analytics	🧪	locked	800	350	{analytics-user}	{analytics-flags}	{experiment_setup,statistical_analysis,auto_winner}	14	4
analytics-flags	Feature Flags	Управление фичами без деплоя	analytics	🚩	locked	500	250	{analytics-ab}	{}	{feature_toggles,gradual_rollout,user_targeting}	8	4
social-achievements	Достижения	Система ачивок и бейджей	social	🎖️	locked	500	300	{commerce-loyalty}	{social-leaderboard}	{achievement_system,badges,progress_tracking}	10	3
social-leaderboard	Лидерборд	Рейтинг топ-покупателей	social	🏅	locked	600	250	{social-achievements}	{social-sharing}	{weekly_top,monthly_top,all_time_top}	6	4
social-sharing	Социальный шеринг	Делись заказами и достижениями	social	📤	locked	400	200	{social-leaderboard,commerce-referral}	{social-reviews}	{share_order,share_achievement,invite_friends}	6	4
social-reviews	Отзывы и рейтинги	Система отзывов на сорта	social	⭐	locked	500	350	{social-sharing}	{}	{strain_reviews,photo_reviews,helpful_votes}	12	3
experience-dosage	Гид по дозировке	Персональные рекомендации по дозе	experience	💊	locked	600	350	{wasm-calculator}	{experience-journal}	{dose_guide,tolerance_tracker,effect_log}	10	3
experience-journal	Дневник сессий	Записывай и анализируй опыт	experience	📔	locked	500	300	{experience-dosage}	{}	{session_log,mood_tracking,strain_notes}	8	4
experience-animations	Анимации и эффекты	Красивые визуальные эффекты	experience	🎨	locked	400	200	{wasm-particles}	{}	{page_transitions,micro_animations,particle_bg}	8	4
core-sommelier	Сомелье	Подбор сортов по предпочтениям	core	🍷	completed	100	200	{core-menu}	{ai-sommelier,wasm-recommendation}	{mood_selection,time_preference,experience_level}	6	1
core-admin	Админ-панель	Управление товарами и заказами	core	⚙️	completed	200	250	{core-cart}	{analytics-dashboard,commerce-inventory}	{product_crud,order_management,admin_auth}	10	1
core-orders	История заказов	Просмотр и отслеживание заказов	core	📦	completed	150	100	{core-cart}	{commerce-tracking,analytics-user}	{order_list,order_status,order_details}	4	1
wasm-core	WASM Core	Базовый модуль WebAssembly для высокопроизводительных вычислений	wasm	⚡	available	300	500	{core-menu}	{wasm-calculator,wasm-particles,wasm-recommendation}	{wasm_runtime,js_bindings,memory_management}	16	2
wasm-calculator	THC/CBD Калькулятор	WASM-калькулятор дозировки и эффектов	wasm	🧮	locked	500	300	{wasm-core}	{experience-dosage}	{dose_calculation,effect_prediction,tolerance_adjustment}	8	2
wasm-particles	Particle Effects	WASM-система частиц для визуальных эффектов	wasm	✨	locked	500	250	{wasm-core}	{experience-animations}	{smoke_effects,glow_particles,confetti}	12	3
wasm-recommendation	Recommendation Engine	WASM-движок рекомендаций на основе ML	wasm	🎯	locked	800	600	{wasm-core,core-sommelier}	{ai-sommelier}	{collaborative_filtering,content_based,hybrid_model}	20	2
wasm-charts	WASM Charts	Высокопроизводительные графики на Canvas	wasm	📊	locked	600	350	{wasm-core}	{analytics-dashboard}	{line_charts,bar_charts,pie_charts,realtime_updates}	14	3
core-menu	Базовое меню	Каталог сортов с фильтрацией	core	📋	completed	0	100	{}	{core-cart,wasm-calculator}	{strain_catalog,category_filter,price_display}	8	1
core-cart	Корзина и заказы	Система корзины и оформления заказов	core	🛒	completed	100	150	{core-menu}	{core-orders,commerce-loyalty}	{cart_management,checkout_flow,order_history}	12	1
wasm-image	Image Processing	WASM-обработка изображений сортов	wasm	🖼️	locked	700	400	{wasm-core}	{future-ar}	{image_filters,compression,color_analysis}	16	4
ai-sommelier	AI Сомелье	Умный подбор сортов с ML-моделью	ai	🤖	locked	1000	800	{wasm-recommendation,core-sommelier}	{ai-chat,ai-prediction}	{ml_recommendations,taste_profile,mood_analysis}	24	2
ai-chat	AI Чат-консультант	Умный чат-бот с пониманием контекста	ai	💬	locked	1200	700	{ai-sommelier}	{future-voice}	{context_understanding,strain_qa,order_assistance}	20	3
ai-prediction	Предиктивная аналитика	Прогнозирование спроса и поведения	ai	🔮	locked	1500	900	{ai-sommelier,analytics-dashboard}	{commerce-dynamic-pricing}	{demand_forecast,churn_prediction,inventory_optimization}	30	3
commerce-loyalty	Программа лояльности	XP, уровни и награды для клиентов	commerce	🏆	available	400	400	{core-cart}	{commerce-referral,social-achievements}	{xp_system,levels,rewards,discounts}	12	2
commerce-referral	Реферальная система	Приглашай друзей - получай бонусы	commerce	🤝	locked	600	350	{commerce-loyalty}	{social-sharing}	{referral_codes,bonus_tracking,viral_mechanics}	8	2
commerce-tracking	Отслеживание доставки	Реалтайм статус доставки	commerce	🛵	locked	500	300	{core-orders}	{experience-notifications}	{live_tracking,eta_calculation,driver_info}	10	2
commerce-inventory	Управление запасами	Автоматизация инвентаря	commerce	📦	locked	700	450	{core-admin}	{commerce-supplier}	{stock_alerts,auto_reorder,batch_tracking}	14	3
commerce-supplier	Интеграция с поставщиками	API для автозаказа у поставщиков	commerce	🏭	locked	900	500	{commerce-inventory}	{}	{supplier_api,auto_ordering,price_comparison}	20	4
experience-notifications	Push-уведомления	Уведомления о заказах и акциях	experience	🔔	locked	400	250	{commerce-tracking}	{}	{order_updates,promo_alerts,restock_notify}	6	3
experience-pwa	PWA Offline Mode	Работа без интернета	experience	📱	locked	600	400	{core-menu}	{}	{offline_catalog,cached_orders,sync_queue}	12	3
experience-i18n	Мультиязычность	Поддержка нескольких языков	experience	🌍	locked	500	300	{core-menu}	{}	{russian,english,thai,chinese}	10	3
experience-a11y	Доступность	Поддержка людей с ограничениями	experience	♿	locked	400	300	{core-menu}	{}	{screen_reader,keyboard_nav,high_contrast}	8	4
future-ar	AR Превью	Смотри сорта в дополненной реальности	future	👓	locked	2000	1000	{wasm-image}	{}	{ar_strain_view,3d_models,size_comparison}	40	5
future-voice	Голосовой ассистент	Заказывай голосом	future	🎤	locked	1800	900	{ai-chat}	{}	{voice_commands,voice_search,voice_checkout}	30	5
future-blockchain	Blockchain Loyalty	NFT-бейджи и токены лояльности	future	🔗	locked	2500	1200	{commerce-loyalty}	{}	{nft_badges,loyalty_tokens,crypto_payments}	50	5
\.


--
-- Data for Name: treasure_hunts; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.treasure_hunts (id, name, description, image_url, black_mark_title, black_mark_description, black_mark_image_url, black_mark_event_date, black_mark_event_location, is_active, starts_at, ends_at, start_lat, start_lon, start_name, created_at, updated_at) FROM stdin;
19d162a4-a434-41f9-838b-629c455ad7f7	E2E Hunt R2	x		Black			\N		f	\N	\N	9.699999809265137	100	Y	2026-05-22 08:59:38.640547	2026-05-22 08:59:38.640547
pirate-quest-phangan	Pirate Quest Koh Phangan	Follow the pirate trail across the island! Visit each checkpoint, scan the QR code, and unlock the Black Mark — a secret pirate party invite.		The Black Mark Party	You have earned the Black Mark! Present this at the door for entry to the secret pirate party on the beach.		\N		f	\N	\N	9.709095001220703	99.9925765991211	Woody Weed Shop	2026-04-12 09:29:19.183117	2026-04-12 09:29:19.183117
\.


--
-- Data for Name: user_achievements; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.user_achievements (telegram_id, achievement_id, unlocked_at, notified) FROM stdin;
1464330678	garden_first_water	2026-08-18 04:09:18.591+00	f
144022504	garden_first_water	2026-08-12 09:44:18.99+00	t
144022504	garden_streak_3	2026-08-14 21:01:51.495+00	t
144022504	garden_first_harvest	2026-08-14 21:01:56.284+00	t
311668439	garden_first_water	2026-08-21 09:17:40.388+00	t
8357233221	garden_first_water	2026-08-23 15:30:05.177+00	f
229866794	garden_first_water	2026-08-25 09:57:30.916+00	f
8420420131	garden_first_water	2026-08-09 11:52:29.392+00	t
8420420131	garden_first_harvest	2026-08-09 11:52:29.392+00	t
8420420131	garden_streak_3	2026-08-12 14:50:10.267+00	t
671473327	garden_first_water	2026-08-25 17:57:09.287+00	f
8420420131	garden_streak_7	2026-08-27 09:27:43.519+00	f
8357233221	garden_streak_3	2026-08-31 17:10:28.865+00	f
8357233221	garden_streak_7	2026-09-07 02:48:05.644+00	f
134224325	garden_first_water	2026-08-20 04:29:57.361+00	t
5976826667	garden_first_water	2026-09-25 12:39:55.309+00	f
565855709	garden_first_water	2026-08-20 01:41:45.247+00	t
7619113218	garden_first_water	2026-09-30 17:13:19.314+00	f
8994710774	garden_first_water	2026-10-04 10:28:12.817+00	f
8420420131	garden_harvest_5	2026-10-15 16:29:01.292+00	f
\.


--
-- Data for Name: user_hunt_progress; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.user_hunt_progress (id, telegram_id, hunt_id, checkpoint_id, checked_in_at, check_in_lat, check_in_lon, check_in_method) FROM stdin;
\.


--
-- Data for Name: user_languages; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.user_languages (telegram_id, language, timezone, first_name, updated_at, last_name, username) FROM stdin;
1556563048	ru	Asia/Bangkok	\N	2026-08-10 07:01:03.966189+00	\N	\N
23520120	en	Asia/Bangkok	Yan	2026-09-02 17:39:09.436757+00	\N	mat3yan
6179488801	en	Asia/Bangkok	Buyan	2026-08-27 07:28:03.64425+00	Luu	buyanluu
1036595048	en	Asia/Bangkok	Artur	2026-08-27 14:38:33.298944+00	Rednikov	e_joy1
764886234	en	Asia/Bangkok	Павел	2026-08-20 04:29:34.858111+00	\N	nasholsya
5879117743	en	Asia/Bangkok	Fil️️	2026-09-24 10:32:25.262945+00	\N	fil_ril
142190129	en	Asia/Bangkok	ИльяⓂ️	2026-08-20 05:17:10.216945+00	\N	Mobilardo
459617908	en	Asia/Bangkok	Vladislav	2026-08-20 05:49:57.470366+00	Sypalo	V_Sypalo
8243862762	en	Asia/Bangkok	Ruslan	2026-08-20 09:20:27.718326+00	Tr	SvoyRustripmaster
229866794	en	Asia/Bangkok	Dmitry	2026-08-20 09:39:29.284919+00	L.	dmtrled
220932098	en	Asia/Bangkok	Евгений	2026-08-20 10:27:11.766564+00	\N	Evgeny575
342257832	en	Asia/Bangkok	Alex Rublev 🀄️	2026-08-20 10:43:29.416927+00	\N	RublevFlow_27
284352897	en	Asia/Bangkok	Julia	2026-08-20 12:29:43.077004+00	\N	julialazarevaaaaa
609390306	en	Asia/Bangkok	Vlad	2026-09-17 12:08:15.090256+00	\N	vlades369
1022184	en	Asia/Bangkok	Kirill	2026-08-20 17:08:02.855982+00	V.	k1ser
217642167	en	Asia/Bangkok	Anatoly	2026-08-28 11:05:41.025819+00	\N	alienslimemonster
38557196	en	Asia/Bangkok	Sergey	2026-08-21 04:21:38.381831+00	Kobyakov	senaa666
1276268856	en	Asia/Bangkok	☀️Vadim (Шаман | Shaman)☀️	2026-08-21 04:22:41.869854+00	\N	TaevaShiva
6264749288	en	Asia/Bangkok	Luke	2026-08-28 15:07:36.204299+00	Berry	\N
706593119	en	Asia/Bangkok	Станислав	2026-08-21 10:16:47.668528+00	\N	\N
5559516986	en	Asia/Bangkok	Handyman / Мастер на час	2026-08-21 15:02:03.068596+00	\N	LoLiPoP_oF
8359904386	en	Asia/Bangkok	Prae	2026-08-21 17:00:44.323461+00	Phattharinya	\N
5626590939	en	Asia/Bangkok	NEETA	2026-09-18 10:15:59.742217+00	\N	\N
334378941	en	Asia/Bangkok	Super	2026-10-14 05:26:08.085439+00	Goose	superXgoose
428503959	en	Asia/Bangkok	Anton	2026-08-23 14:56:40.127359+00	\N	antonalova1
869487858	en	Asia/Bangkok	Swami	2026-09-18 10:33:50.621578+00	Sasha	swami_sasha
982576023	en	Asia/Bangkok	Sergej	2026-09-04 04:46:11.982749+00	Vorobjov	Sergej_Vorobjov
7619113218	en	Asia/Bangkok	Роман	2026-09-30 17:12:15.812774+00	\N	romanbid
205563889	en	Asia/Bangkok	Dobro	2026-09-19 01:30:17.647406+00	\N	dobrophangan
671473327	en	Asia/Bangkok	Den	2026-09-09 19:31:38.174322+00	\N	represent_0
88675577	en	Asia/Bangkok	Masha	2026-08-24 08:37:16.515526+00	\N	Masha_Mika1
215512576	en	Asia/Bangkok	Полиночка 💒	2026-08-31 09:19:26.173277+00	\N	inner28temple
453275682	en	Asia/Bangkok	Борис	2026-08-24 09:44:03.976116+00	Тихонов	boristikhonov
242699402	en	Asia/Bangkok	Sergei	2026-09-19 07:33:34.576201+00	Phangan Life	kosmomagic
170424279	en	Asia/Bangkok	j.in	2026-08-31 11:48:10.16536+00	\N	jahinfo
352344391	en	Asia/Bangkok	Andy	2026-08-31 12:35:27.977457+00	Mus	owlthewall
8357233221	en	Asia/Bangkok	Angy	2026-09-10 04:23:30.342+00	Black	angyblck
572887829	en	Asia/Bangkok	AYA YA	2026-09-24 11:36:31.454422+00	\N	mi_aya_ya
635651868	en	Asia/Bangkok	Arthur	2026-09-19 09:21:59.114724+00	Klassen	artkls
8570682718	en	Asia/Bangkok	Mr Bee	2026-08-31 15:24:42.808917+00	\N	hel1ados
210052469	en	Asia/Bangkok	Tony	2026-08-25 13:35:28.90471+00	\N	Sketch4
90197648	en	Asia/Bangkok	Aleksandr	2026-09-19 11:06:12.333389+00	P	sloyka
105172340	en	Asia/Bangkok	💎	2026-08-25 14:53:15.258401+00	\N	unclesnow
586765569	en	Asia/Bangkok	Geneva	2026-08-25 15:57:34.95732+00	\N	evgeniaKusher
830744943	en	Asia/Bangkok	S	2026-09-19 13:19:59.268033+00	\N	Sap_paS
68913625	en	Asia/Bangkok	Ильин Илья | Трейдер-иммигрант💙	2026-08-26 07:19:48.420745+00	\N	ilyailin90
2470029	en	Asia/Bangkok	Миша	2026-09-07 02:02:28.607639+00	\N	mi4asib
252963859	en	Asia/Bangkok	Міхаїл	2026-08-26 12:36:47.721767+00	Цієр	miketsier
103850635	en	Asia/Bangkok	Андрей	2026-09-07 11:26:32.109373+00	\N	on_tm
940774022	en	Asia/Bangkok	Aleksandr	2026-08-26 15:00:25.725626+00	\N	ALEKSAHGP
7673883710	en	Asia/Bangkok	tommy	2026-10-02 11:07:14.827936+00	z	Biggmsaster
1697882482	en	Asia/Bangkok	Егор	2026-09-07 20:11:33.352185+00	\N	papito007
5537051407	en	Asia/Bangkok	Evgeny	2026-09-20 05:40:40.839039+00	Kozhevnikov 🥕	evgenykozhevnikov1980
8827038649	en	Asia/Bangkok	AjaX | Ph.L	2026-09-22 07:58:45.988175+00	\N	ajax_connect
8106042855	en	Asia/Bangkok	Alex	2026-09-02 01:09:34.933237+00	Tumanov	Benarius
8684261566	en	Asia/Bangkok	Regina	2026-09-02 04:31:37.934269+00	Zhurik	reginaone
1059072621	en	Asia/Bangkok	Антон	2026-09-02 06:49:17.728781+00	\N	Sansey3
435495928	en	Asia/Bangkok	Stv	2026-09-11 15:46:16.589585+00	\N	stign_msk
1329110173	en	Asia/Bangkok	Lil	2026-09-12 10:01:56.133501+00	T	lil_t_tattoo
272687906	en	Asia/Bangkok	Pashooo	2026-09-02 17:16:18.160433+00	9	pashooo9
7592200598	en	Asia/Bangkok	Evgenii	2026-10-04 08:13:48.90886+00	Mekk PRO broker // fitness trainer // english teacher	evgeniimekk
8994710774	en	Asia/Bangkok	Precious	2026-10-13 06:58:37.593582+00	Woody	\N
468967673	en	Asia/Bangkok	Andrey	2026-10-10 12:33:04.479852+00	Yellow	yyeeeellow
8016439369	en	Asia/Bangkok	Jo	2026-09-27 07:13:22.918133+00	Jo	\N
1005085602	en	Asia/Bangkok	Braivs	2026-09-30 02:13:40.333185+00	\N	astralpower
134224325	en	Asia/Bangkok	ПАВЕЛ	2026-09-15 18:21:44.711156+00	КЭШ	RoyalGCash
479975306	en	Asia/Bangkok	Ekaterina	2026-09-23 06:12:04.54309+00	Rubi	KatyaRubi
1416751909	en	Asia/Bangkok	RomamoR	2026-09-16 14:45:51.555435+00	\N	rom_sensei
36445446	en	Asia/Bangkok	Dino	2026-09-23 10:02:15.545443+00	dino	Dinoman
1406693245	en	Asia/Bangkok	murmurmur	2026-09-24 08:27:24.299539+00	\N	murmuratmur
1108646417	en	Asia/Bangkok	h	2026-09-27 09:26:12.458024+00	hh	\N
559055602	en	Asia/Bangkok	Андреаночка	2026-10-14 05:16:58.954114+00	\N	andreanochka02
8778306858	en	Asia/Bangkok	Arm	2026-09-27 16:21:47.453376+00	Sarawut	\N
5976826667	en	Asia/Bangkok	STim	2026-10-08 02:31:20.372786+00	\N	STimArt
8886835967	en	Asia/Bangkok	Ajax | KERYX	2026-10-08 14:44:48.881113+00	\N	keryx_connect
8896834648	en	Asia/Bangkok	Артем	2026-10-12 07:33:20.078379+00	Давыдов	ARTEM_DAVIDOV777
435572800	en	Asia/Bangkok	Gaia	2026-10-14 13:57:18.530396+00	@playom	playom
329151974	en	Asia/Bangkok	Anastasiya	2026-10-14 13:59:56.443696+00	\N	n_mialove
6571881707	en	Asia/Bangkok	Fon	2026-10-16 05:13:20.490694+00	Fon	\N
8148336328	en	Asia/Bangkok	Francis	2026-10-16 09:58:18.64355+00	S	francisbs02
6567963664	en	Asia/Bangkok	👤	2026-10-16 18:29:20.660463+00	\N	imtruenick
217424785	en	Asia/Bangkok	Юрий 🪬	2026-11-03 13:47:11.54444+00	\N	vasyukof
688934363	en	Asia/Bangkok	Анастасия | YOGA🧚	2026-11-03 13:48:46.238751+00	\N	ana_leggero
468902464	en	Asia/Bangkok	M2ger	2026-11-03 13:48:05.906647+00	\N	zenmst
311668439	en	Asia/Bangkok	Маг	2026-11-03 13:49:51.515772+00	Волшебник	Mag_BoJIIIIe6Huk
565855709	en	Asia/Bangkok	GS	2026-11-03 13:57:26.350784+00	\N	Chirackkk
144022504	en	Asia/Bangkok	Dmitrii	2026-12-16 11:22:55.99275+00	T27 DEV	t27_dev
417055688	en	Asia/Bangkok	∞	2026-11-03 14:05:28.634348+00	\N	vltbrain
8420420131	en	Asia/Bangkok	Tim	2026-12-19 15:51:20.992554+00	\N	Best_WoodyWeed
568430382	en	Asia/Bangkok	Евгений	2026-11-03 13:54:13.816753+00	\N	Evgenii_2567
802109672	en	Asia/Bangkok	Алина @AlinaSokk	2026-12-11 06:50:54.804778+00	\N	AlinaSokk
474483037	en	Asia/Bangkok	Евгений Александров	2026-12-15 04:26:53.64662+00	\N	aleksandrovhost
9084266170	en	Asia/Bangkok	asiasi	2026-12-17 02:30:05.094666+00	\N	\N
\.


--
-- Data for Name: user_plants; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.user_plants (id, user_id, strain_id, strain_name, current_stage, planted_at, is_completed, harvested_at, reward_claimed, created_at, water_count, last_watered_at) FROM stdin;
plant_1776934629696_pitekk4vb	guest	mac-1	MAC 1	seed	2026-04-23 08:57:09.697916	f	\N	f	2026-04-23 08:57:09.697916	0	\N
plant_1775986229759_n6jic0ob2	8420420131	banana-fritter	BANANA FRITTER	seed	2026-04-12 09:30:29.76151	f	\N	f	2026-04-12 09:30:29.76151	6	2026-04-23 10:02:33.664154
plant_1776012382406_1lalglwip	144022504	dipz	DIPZ	seed	2026-04-12 16:46:22.408415	f	\N	f	2026-04-12 16:46:22.408415	3	2026-04-23 17:25:41.383406
plant_1776862681887_zofpx66c1	134224325	-top-subzero-cherry	❄️ Top Subzero Cherry	seed	2026-04-22 12:58:01.917187	f	\N	f	2026-04-22 12:58:01.917187	2	2026-04-25 15:34:49.613804
plant_1776170027864_mztnqk9e7	671473327	-black-patronus	🖤 Black Patronus	seed	2026-04-14 12:33:47.888827	f	\N	f	2026-04-14 12:33:47.888827	12	2026-04-28 05:01:16.726247
plant_1776180476792_rcjm5pvqb	6445259715	-v6-haze	🎧 V6 Haze	seed	2026-04-14 15:27:56.794628	f	\N	f	2026-04-14 15:27:56.794628	8	2026-04-28 05:07:09.23205
plant_1776938552700_ghb522aj3	8420420131	mac-1	MAC 1	seed	2026-04-23 10:02:32.701993	f	\N	f	2026-04-23 10:02:32.701993	3	2026-04-28 09:28:00.732272
plant_1776787465145_dzkru02yi	64112800	milk-monkey	MILK MONKEY	seed	2026-04-21 16:04:25.174888	f	\N	f	2026-04-21 16:04:25.174888	4	2026-04-28 10:04:14.592225
\.


--
-- Data for Name: user_quest_progress; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.user_quest_progress (id, telegram_id, location_id, scanned_at) FROM stdin;
\.


--
-- Data for Name: user_settings; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.user_settings (telegram_id, language, created_at, updated_at, first_name, is_blocked, timezone) FROM stdin;
671473327	ru	2026-04-12 16:49:32.397369	2026-04-12 16:49:32.404028	D	f	Europe/Moscow
64112800	ru	2026-04-21 16:01:41.502596	2026-04-21 16:01:41.5182	Leo	f	Europe/Moscow
304410262	ru	2026-04-22 10:49:39.92699	2026-04-24 13:27:06.133532	Viktor	f	Europe/Moscow
8417088707	ru	2026-04-22 08:56:44.299607	2026-04-22 08:56:44.318522	Андрей	f	Europe/Moscow
6146396723	en	2026-04-12 11:18:01.232691	2026-04-12 11:19:02.519107	josh	f	Asia/Bangkok
134224325	ru	2026-04-23 08:57:10.010076	2026-04-25 16:56:02.450451	ПАВЕЛ	f	Europe/Moscow
8420420131	ru	2026-04-12 11:21:15.293681	2026-04-27 17:00:10.487023	Tim	f	Europe/Moscow
435572800	ru	2026-04-14 06:45:41.421635	2026-04-14 06:45:41.430818	Gaia @playom	f	Europe/Moscow
762202484	ru	2026-04-23 09:09:01.789998	2026-04-28 04:43:27.935989	Фёдор	f	Europe/Moscow
8745037971	ru	2026-04-26 07:39:16.782228	2026-04-26 07:39:16.795843	Dino	f	Europe/Moscow
144022504	ru	2026-04-12 09:29:42.709381	2026-04-27 20:37:22.864006	Dmitrii	f	Europe/Moscow
692405850	ru	2026-04-16 14:36:53.906371	2026-04-16 14:36:54.113306	Valentin	f	Europe/Moscow
88675577	ru	2026-04-18 16:45:36.311117	2026-04-18 16:45:36.511664	Masha	f	Europe/Moscow
\.


--
-- Data for Name: user_stars; Type: TABLE DATA; Schema: public; Owner: woody_bot
--

COPY public.user_stars (telegram_id, balance, updated_at) FROM stdin;
8420420131	538	2026-10-08 14:55:42.132437+00
144022504	93	2026-08-26 09:48:43.156235+00
565855709	327	2026-09-11 08:47:16.609879+00
229866794	28	2026-09-03 14:29:51.236509+00
311668439	15	2026-07-15 11:57:26.873812+00
250330133	2	2026-08-18 15:12:21.043199+00
134224325	50	2026-09-13 08:27:01.66772+00
468902464	5	2026-11-03 13:48:39.084792+00
\.


--
-- Name: admin_audit_id_seq; Type: SEQUENCE SET; Schema: public; Owner: woody_bot
--

SELECT pg_catalog.setval('public.admin_audit_id_seq', 1, false);


--
-- Name: admin_tasks_id_seq; Type: SEQUENCE SET; Schema: public; Owner: woody_bot
--

SELECT pg_catalog.setval('public.admin_tasks_id_seq', 1, false);


--
-- Name: block_history_id_seq; Type: SEQUENCE SET; Schema: public; Owner: woody_bot
--

SELECT pg_catalog.setval('public.block_history_id_seq', 1, false);


--
-- Name: client_error_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: woody_bot
--

SELECT pg_catalog.setval('public.client_error_logs_id_seq', 88, true);


--
-- Name: engagement_log_id_seq; Type: SEQUENCE SET; Schema: public; Owner: woody_bot
--

SELECT pg_catalog.setval('public.engagement_log_id_seq', 51, true);


--
-- Name: event_comments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: woody_bot
--

SELECT pg_catalog.setval('public.event_comments_id_seq', 1, false);


--
-- Name: group_fact_posts_id_seq; Type: SEQUENCE SET; Schema: public; Owner: woody_bot
--

SELECT pg_catalog.setval('public.group_fact_posts_id_seq', 1, false);


--
-- Name: location_quest_locations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: woody_bot
--

SELECT pg_catalog.setval('public.location_quest_locations_id_seq', 11, true);


--
-- Name: manager_commissions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: woody_bot
--

SELECT pg_catalog.setval('public.manager_commissions_id_seq', 1, false);


--
-- Name: manager_payouts_id_seq; Type: SEQUENCE SET; Schema: public; Owner: woody_bot
--

SELECT pg_catalog.setval('public.manager_payouts_id_seq', 1, false);


--
-- Name: message_history_id_seq; Type: SEQUENCE SET; Schema: public; Owner: woody_bot
--

SELECT pg_catalog.setval('public.message_history_id_seq', 1, false);


--
-- Name: order_fraud_events_id_seq; Type: SEQUENCE SET; Schema: public; Owner: woody_bot
--

SELECT pg_catalog.setval('public.order_fraud_events_id_seq', 5, true);


--
-- Name: pirate_quest_stages_id_seq; Type: SEQUENCE SET; Schema: public; Owner: woody_bot
--

SELECT pg_catalog.setval('public.pirate_quest_stages_id_seq', 3, true);


--
-- Name: profile_quest_stages_id_seq; Type: SEQUENCE SET; Schema: public; Owner: woody_bot
--

SELECT pg_catalog.setval('public.profile_quest_stages_id_seq', 3, true);


--
-- Name: profile_quests_id_seq; Type: SEQUENCE SET; Schema: public; Owner: woody_bot
--

SELECT pg_catalog.setval('public.profile_quests_id_seq', 1, true);


--
-- Name: strain_of_day_log_id_seq; Type: SEQUENCE SET; Schema: public; Owner: woody_bot
--

SELECT pg_catalog.setval('public.strain_of_day_log_id_seq', 5, true);


--
-- Name: user_quest_progress_id_seq; Type: SEQUENCE SET; Schema: public; Owner: woody_bot
--

SELECT pg_catalog.setval('public.user_quest_progress_id_seq', 1, false);


--
-- Name: _schema_migrations _schema_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public._schema_migrations
    ADD CONSTRAINT _schema_migrations_pkey PRIMARY KEY (name);


--
-- Name: _sqlx_migrations _sqlx_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public._sqlx_migrations
    ADD CONSTRAINT _sqlx_migrations_pkey PRIMARY KEY (version);


--
-- Name: accessories accessories_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.accessories
    ADD CONSTRAINT accessories_pkey PRIMARY KEY (id);


--
-- Name: accessory_sets accessory_sets_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.accessory_sets
    ADD CONSTRAINT accessory_sets_pkey PRIMARY KEY (id);


--
-- Name: achievements achievements_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.achievements
    ADD CONSTRAINT achievements_pkey PRIMARY KEY (id);


--
-- Name: admin_audit admin_audit_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.admin_audit
    ADD CONSTRAINT admin_audit_pkey PRIMARY KEY (id);


--
-- Name: admin_tasks admin_tasks_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.admin_tasks
    ADD CONSTRAINT admin_tasks_pkey PRIMARY KEY (id);


--
-- Name: ar_mark_collections ar_mark_collections_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.ar_mark_collections
    ADD CONSTRAINT ar_mark_collections_pkey PRIMARY KEY (id);


--
-- Name: ar_mark_collections ar_mark_collections_telegram_id_ar_mark_id_key; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.ar_mark_collections
    ADD CONSTRAINT ar_mark_collections_telegram_id_ar_mark_id_key UNIQUE (telegram_id, ar_mark_id);


--
-- Name: ar_marks_daily ar_marks_daily_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.ar_marks_daily
    ADD CONSTRAINT ar_marks_daily_pkey PRIMARY KEY (id);


--
-- Name: ar_marks_daily ar_marks_daily_quest_place_id_mark_date_key; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.ar_marks_daily
    ADD CONSTRAINT ar_marks_daily_quest_place_id_mark_date_key UNIQUE (quest_place_id, mark_date);


--
-- Name: bike_service_records bike_service_records_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.bike_service_records
    ADD CONSTRAINT bike_service_records_pkey PRIMARY KEY (id);


--
-- Name: bike_units bike_units_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.bike_units
    ADD CONSTRAINT bike_units_pkey PRIMARY KEY (id);


--
-- Name: bike_units bike_units_unit_code_key; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.bike_units
    ADD CONSTRAINT bike_units_unit_code_key UNIQUE (unit_code);


--
-- Name: bikes bikes_key_key; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.bikes
    ADD CONSTRAINT bikes_key_key UNIQUE (key);


--
-- Name: bikes bikes_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.bikes
    ADD CONSTRAINT bikes_pkey PRIMARY KEY (id);


--
-- Name: block_history block_history_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.block_history
    ADD CONSTRAINT block_history_pkey PRIMARY KEY (id);


--
-- Name: bonus_transactions bonus_transactions_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.bonus_transactions
    ADD CONSTRAINT bonus_transactions_pkey PRIMARY KEY (id);


--
-- Name: cart_items cart_items_cart_id_kind_catalog_id_rental_dates_key; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_cart_id_kind_catalog_id_rental_dates_key UNIQUE (cart_id, kind, catalog_id, rental_start, rental_end);


--
-- Name: cart_items cart_items_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_pkey PRIMARY KEY (id);


--
-- Name: carts carts_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.carts
    ADD CONSTRAINT carts_pkey PRIMARY KEY (id);


--
-- Name: carts carts_telegram_id_key; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.carts
    ADD CONSTRAINT carts_telegram_id_key UNIQUE (telegram_id);


--
-- Name: class_discounts class_discounts_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.class_discounts
    ADD CONSTRAINT class_discounts_pkey PRIMARY KEY (class);


--
-- Name: client_error_logs client_error_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.client_error_logs
    ADD CONSTRAINT client_error_logs_pkey PRIMARY KEY (id);


--
-- Name: client_event_logs client_event_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.client_event_logs
    ADD CONSTRAINT client_event_logs_pkey PRIMARY KEY (id);


--
-- Name: delivery_zones delivery_zones_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.delivery_zones
    ADD CONSTRAINT delivery_zones_pkey PRIMARY KEY (id);


--
-- Name: engagement_log engagement_log_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.engagement_log
    ADD CONSTRAINT engagement_log_pkey PRIMARY KEY (id);


--
-- Name: event_bookings event_bookings_event_id_telegram_id_idempotency_key_key; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.event_bookings
    ADD CONSTRAINT event_bookings_event_id_telegram_id_idempotency_key_key UNIQUE (event_id, telegram_id, idempotency_key);


--
-- Name: event_bookings event_bookings_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.event_bookings
    ADD CONSTRAINT event_bookings_pkey PRIMARY KEY (id);


--
-- Name: event_comments event_comments_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.event_comments
    ADD CONSTRAINT event_comments_pkey PRIMARY KEY (id);


--
-- Name: event_photos event_photos_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.event_photos
    ADD CONSTRAINT event_photos_pkey PRIMARY KEY (id);


--
-- Name: event_quests event_quests_event_id_quest_name_key; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.event_quests
    ADD CONSTRAINT event_quests_event_id_quest_name_key UNIQUE (event_id, quest_name);


--
-- Name: event_quests event_quests_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.event_quests
    ADD CONSTRAINT event_quests_pkey PRIMARY KEY (id);


--
-- Name: events events_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.events
    ADD CONSTRAINT events_pkey PRIMARY KEY (id);


--
-- Name: game_config game_config_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.game_config
    ADD CONSTRAINT game_config_pkey PRIMARY KEY (id);


--
-- Name: game_high_scores game_high_scores_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.game_high_scores
    ADD CONSTRAINT game_high_scores_pkey PRIMARY KEY (telegram_id);


--
-- Name: garden_config garden_config_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.garden_config
    ADD CONSTRAINT garden_config_pkey PRIMARY KEY (id);


--
-- Name: garden_plants garden_plants_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.garden_plants
    ADD CONSTRAINT garden_plants_pkey PRIMARY KEY (id);


--
-- Name: garden_rewards garden_rewards_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.garden_rewards
    ADD CONSTRAINT garden_rewards_pkey PRIMARY KEY (id);


--
-- Name: group_fact_posts group_fact_posts_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.group_fact_posts
    ADD CONSTRAINT group_fact_posts_pkey PRIMARY KEY (id);


--
-- Name: hunt_checkpoints hunt_checkpoints_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.hunt_checkpoints
    ADD CONSTRAINT hunt_checkpoints_pkey PRIMARY KEY (id);


--
-- Name: hunt_checkpoints hunt_checkpoints_qr_token_key; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.hunt_checkpoints
    ADD CONSTRAINT hunt_checkpoints_qr_token_key UNIQUE (qr_token);


--
-- Name: lab_certificates lab_certificates_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.lab_certificates
    ADD CONSTRAINT lab_certificates_pkey PRIMARY KEY (id);


--
-- Name: location_quest_locations location_quest_locations_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.location_quest_locations
    ADD CONSTRAINT location_quest_locations_pkey PRIMARY KEY (id);


--
-- Name: location_quest_locations location_quest_locations_qr_token_key; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.location_quest_locations
    ADD CONSTRAINT location_quest_locations_qr_token_key UNIQUE (qr_token);


--
-- Name: loyalty_config loyalty_config_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.loyalty_config
    ADD CONSTRAINT loyalty_config_pkey PRIMARY KEY (id);


--
-- Name: loyalty_idempotency_keys loyalty_idempotency_keys_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.loyalty_idempotency_keys
    ADD CONSTRAINT loyalty_idempotency_keys_pkey PRIMARY KEY (key);


--
-- Name: loyalty_profiles loyalty_profiles_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.loyalty_profiles
    ADD CONSTRAINT loyalty_profiles_pkey PRIMARY KEY (telegram_id);


--
-- Name: loyalty_profiles loyalty_profiles_referral_code_key; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.loyalty_profiles
    ADD CONSTRAINT loyalty_profiles_referral_code_key UNIQUE (referral_code);


--
-- Name: loyalty_tiers loyalty_tiers_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.loyalty_tiers
    ADD CONSTRAINT loyalty_tiers_pkey PRIMARY KEY (tier);


--
-- Name: manager_commissions manager_commissions_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.manager_commissions
    ADD CONSTRAINT manager_commissions_pkey PRIMARY KEY (id);


--
-- Name: manager_payouts manager_payouts_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.manager_payouts
    ADD CONSTRAINT manager_payouts_pkey PRIMARY KEY (id);


--
-- Name: managers managers_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.managers
    ADD CONSTRAINT managers_pkey PRIMARY KEY (telegram_id);


--
-- Name: managers managers_ref_code_key; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.managers
    ADD CONSTRAINT managers_ref_code_key UNIQUE (ref_code);


--
-- Name: message_history message_history_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.message_history
    ADD CONSTRAINT message_history_pkey PRIMARY KEY (id);


--
-- Name: notification_queue notification_queue_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.notification_queue
    ADD CONSTRAINT notification_queue_pkey PRIMARY KEY (id);


--
-- Name: order_fraud_events order_fraud_events_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.order_fraud_events
    ADD CONSTRAINT order_fraud_events_pkey PRIMARY KEY (id);


--
-- Name: order_idempotency_keys order_idempotency_keys_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.order_idempotency_keys
    ADD CONSTRAINT order_idempotency_keys_pkey PRIMARY KEY (key);


--
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (id);


--
-- Name: pirate_quest_config pirate_quest_config_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.pirate_quest_config
    ADD CONSTRAINT pirate_quest_config_pkey PRIMARY KEY (id);


--
-- Name: pirate_quest_prizes pirate_quest_prizes_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.pirate_quest_prizes
    ADD CONSTRAINT pirate_quest_prizes_pkey PRIMARY KEY (code);


--
-- Name: pirate_quest_prizes pirate_quest_prizes_telegram_id_key; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.pirate_quest_prizes
    ADD CONSTRAINT pirate_quest_prizes_telegram_id_key UNIQUE (telegram_id);


--
-- Name: pirate_quest_progress pirate_quest_progress_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.pirate_quest_progress
    ADD CONSTRAINT pirate_quest_progress_pkey PRIMARY KEY (telegram_id, stage_id);


--
-- Name: pirate_quest_stages pirate_quest_stages_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.pirate_quest_stages
    ADD CONSTRAINT pirate_quest_stages_pkey PRIMARY KEY (id);


--
-- Name: places places_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.places
    ADD CONSTRAINT places_pkey PRIMARY KEY (id);


--
-- Name: plant_rewards plant_rewards_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.plant_rewards
    ADD CONSTRAINT plant_rewards_pkey PRIMARY KEY (id);


--
-- Name: profile_quest_entries profile_quest_entries_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.profile_quest_entries
    ADD CONSTRAINT profile_quest_entries_pkey PRIMARY KEY (telegram_id, quest_id);


--
-- Name: profile_quest_progress profile_quest_progress_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.profile_quest_progress
    ADD CONSTRAINT profile_quest_progress_pkey PRIMARY KEY (telegram_id, stage_id);


--
-- Name: profile_quest_stages profile_quest_stages_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.profile_quest_stages
    ADD CONSTRAINT profile_quest_stages_pkey PRIMARY KEY (id);


--
-- Name: profile_quests profile_quests_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.profile_quests
    ADD CONSTRAINT profile_quests_pkey PRIMARY KEY (id);


--
-- Name: promo_deliveries promo_deliveries_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.promo_deliveries
    ADD CONSTRAINT promo_deliveries_pkey PRIMARY KEY (dedup_key, telegram_id);


--
-- Name: promo_muted promo_muted_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.promo_muted
    ADD CONSTRAINT promo_muted_pkey PRIMARY KEY (telegram_id);


--
-- Name: promo_posts promo_posts_dedup_key_key; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.promo_posts
    ADD CONSTRAINT promo_posts_dedup_key_key UNIQUE (dedup_key);


--
-- Name: promo_posts promo_posts_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.promo_posts
    ADD CONSTRAINT promo_posts_pkey PRIMARY KEY (id);


--
-- Name: quest_bookings quest_bookings_idempotency_key_key; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.quest_bookings
    ADD CONSTRAINT quest_bookings_idempotency_key_key UNIQUE (idempotency_key);


--
-- Name: quest_bookings quest_bookings_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.quest_bookings
    ADD CONSTRAINT quest_bookings_pkey PRIMARY KEY (id);


--
-- Name: quest_bookings quest_bookings_quest_id_telegram_id_key; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.quest_bookings
    ADD CONSTRAINT quest_bookings_quest_id_telegram_id_key UNIQUE (quest_id, telegram_id);


--
-- Name: quest_places quest_places_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.quest_places
    ADD CONSTRAINT quest_places_pkey PRIMARY KEY (id);


--
-- Name: quests quests_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.quests
    ADD CONSTRAINT quests_pkey PRIMARY KEY (id);


--
-- Name: referral_events referral_events_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.referral_events
    ADD CONSTRAINT referral_events_pkey PRIMARY KEY (id);


--
-- Name: referral_events referral_events_referred_id_key; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.referral_events
    ADD CONSTRAINT referral_events_referred_id_key UNIQUE (referred_id);


--
-- Name: referral_milestones referral_milestones_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.referral_milestones
    ADD CONSTRAINT referral_milestones_pkey PRIMARY KEY (referrer_id, milestone);


--
-- Name: rental_terms rental_terms_band_key; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.rental_terms
    ADD CONSTRAINT rental_terms_band_key UNIQUE (band);


--
-- Name: rental_terms rental_terms_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.rental_terms
    ADD CONSTRAINT rental_terms_pkey PRIMARY KEY (id);


--
-- Name: sets sets_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.sets
    ADD CONSTRAINT sets_pkey PRIMARY KEY (id);


--
-- Name: share_events share_events_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.share_events
    ADD CONSTRAINT share_events_pkey PRIMARY KEY (id);


--
-- Name: stars_idempotency_keys stars_idempotency_keys_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.stars_idempotency_keys
    ADD CONSTRAINT stars_idempotency_keys_pkey PRIMARY KEY (external_tx_id);


--
-- Name: stars_transactions stars_transactions_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.stars_transactions
    ADD CONSTRAINT stars_transactions_pkey PRIMARY KEY (id);


--
-- Name: strain_of_day_log strain_of_day_log_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.strain_of_day_log
    ADD CONSTRAINT strain_of_day_log_pkey PRIMARY KEY (id);


--
-- Name: strain_reviews strain_reviews_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.strain_reviews
    ADD CONSTRAINT strain_reviews_pkey PRIMARY KEY (id);


--
-- Name: strains strains_name_unique; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.strains
    ADD CONSTRAINT strains_name_unique UNIQUE (name);


--
-- Name: strains strains_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.strains
    ADD CONSTRAINT strains_pkey PRIMARY KEY (id);


--
-- Name: tea_products tea_products_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.tea_products
    ADD CONSTRAINT tea_products_pkey PRIMARY KEY (id);


--
-- Name: tea_sets tea_sets_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.tea_sets
    ADD CONSTRAINT tea_sets_pkey PRIMARY KEY (id);


--
-- Name: tech_nodes tech_nodes_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.tech_nodes
    ADD CONSTRAINT tech_nodes_pkey PRIMARY KEY (id);


--
-- Name: treasure_hunts treasure_hunts_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.treasure_hunts
    ADD CONSTRAINT treasure_hunts_pkey PRIMARY KEY (id);


--
-- Name: pirate_quest_stages uq_pirate_quest_stages_order; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.pirate_quest_stages
    ADD CONSTRAINT uq_pirate_quest_stages_order UNIQUE (stage_order) DEFERRABLE;


--
-- Name: pirate_quest_stages uq_pirate_quest_stages_token; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.pirate_quest_stages
    ADD CONSTRAINT uq_pirate_quest_stages_token UNIQUE (qr_token);


--
-- Name: profile_quest_stages uq_profile_quest_stage_order; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.profile_quest_stages
    ADD CONSTRAINT uq_profile_quest_stage_order UNIQUE (quest_id, stage_order) DEFERRABLE;


--
-- Name: user_achievements user_achievements_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.user_achievements
    ADD CONSTRAINT user_achievements_pkey PRIMARY KEY (telegram_id, achievement_id);


--
-- Name: user_hunt_progress user_hunt_progress_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.user_hunt_progress
    ADD CONSTRAINT user_hunt_progress_pkey PRIMARY KEY (id);


--
-- Name: user_hunt_progress user_hunt_progress_telegram_id_checkpoint_id_key; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.user_hunt_progress
    ADD CONSTRAINT user_hunt_progress_telegram_id_checkpoint_id_key UNIQUE (telegram_id, checkpoint_id);


--
-- Name: user_languages user_languages_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.user_languages
    ADD CONSTRAINT user_languages_pkey PRIMARY KEY (telegram_id);


--
-- Name: user_plants user_plants_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.user_plants
    ADD CONSTRAINT user_plants_pkey PRIMARY KEY (id);


--
-- Name: user_quest_progress user_quest_progress_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.user_quest_progress
    ADD CONSTRAINT user_quest_progress_pkey PRIMARY KEY (id);


--
-- Name: user_quest_progress user_quest_progress_telegram_id_location_id_key; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.user_quest_progress
    ADD CONSTRAINT user_quest_progress_telegram_id_location_id_key UNIQUE (telegram_id, location_id);


--
-- Name: user_settings user_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.user_settings
    ADD CONSTRAINT user_settings_pkey PRIMARY KEY (telegram_id);


--
-- Name: user_stars user_stars_pkey; Type: CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.user_stars
    ADD CONSTRAINT user_stars_pkey PRIMARY KEY (telegram_id);


--
-- Name: admin_audit_ts_idx; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX admin_audit_ts_idx ON public.admin_audit USING btree (ts DESC);


--
-- Name: admin_tasks_admin_idx; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX admin_tasks_admin_idx ON public.admin_tasks USING btree (admin_telegram_id, created_at DESC);


--
-- Name: admin_tasks_status_idx; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX admin_tasks_status_idx ON public.admin_tasks USING btree (status, created_at DESC);


--
-- Name: event_comments_event_idx; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX event_comments_event_idx ON public.event_comments USING btree (event_id, created_at DESC);


--
-- Name: event_comments_parent_idx; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX event_comments_parent_idx ON public.event_comments USING btree (parent_comment_id);


--
-- Name: event_comments_user_idx; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX event_comments_user_idx ON public.event_comments USING btree (telegram_id, created_at DESC);


--
-- Name: idx_ar_collections_date; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_ar_collections_date ON public.ar_mark_collections USING btree (collected_at);


--
-- Name: idx_ar_collections_user; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_ar_collections_user ON public.ar_mark_collections USING btree (telegram_id);


--
-- Name: idx_ar_marks_date; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_ar_marks_date ON public.ar_marks_daily USING btree (mark_date);


--
-- Name: idx_bike_service_records_bike_unit_id; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_bike_service_records_bike_unit_id ON public.bike_service_records USING btree (bike_unit_id);


--
-- Name: idx_bike_service_records_recorded_at; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_bike_service_records_recorded_at ON public.bike_service_records USING btree (recorded_at DESC);


--
-- Name: idx_bike_service_records_status; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_bike_service_records_status ON public.bike_service_records USING btree (status);


--
-- Name: idx_bike_units_bike_id; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_bike_units_bike_id ON public.bike_units USING btree (bike_id);


--
-- Name: idx_bike_units_status; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_bike_units_status ON public.bike_units USING btree (status);


--
-- Name: idx_bikes_class; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_bikes_class ON public.bikes USING btree (class);


--
-- Name: idx_bikes_offered_sort; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_bikes_offered_sort ON public.bikes USING btree (offered, sort_order);


--
-- Name: idx_block_history_user_created; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_block_history_user_created ON public.block_history USING btree (telegram_id, created_at DESC);


--
-- Name: idx_bonus_transactions_related_order_id; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_bonus_transactions_related_order_id ON public.bonus_transactions USING btree (related_order_id) WHERE (related_order_id IS NOT NULL);


--
-- Name: idx_bonus_transactions_telegram_id; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_bonus_transactions_telegram_id ON public.bonus_transactions USING btree (telegram_id);


--
-- Name: idx_cart_items_cart_id; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_cart_items_cart_id ON public.cart_items USING btree (cart_id);


--
-- Name: idx_cart_items_rental_dates; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_cart_items_rental_dates ON public.cart_items USING btree (rental_start, rental_end) WHERE (rental_start IS NOT NULL);


--
-- Name: idx_cart_items_undated_line; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE UNIQUE INDEX idx_cart_items_undated_line ON public.cart_items USING btree (cart_id, kind, catalog_id) WHERE ((rental_start IS NULL) AND (rental_end IS NULL));


--
-- Name: idx_carts_second_nudge; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_carts_second_nudge ON public.carts USING btree (reminder_count, first_reminder_sent_at) WHERE (reminder_count = 1);


--
-- Name: idx_carts_telegram_id; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_carts_telegram_id ON public.carts USING btree (telegram_id);


--
-- Name: idx_client_error_logs_hash; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_client_error_logs_hash ON public.client_error_logs USING btree (message_hash);


--
-- Name: idx_client_error_logs_occurred_at; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_client_error_logs_occurred_at ON public.client_error_logs USING btree (occurred_at DESC);


--
-- Name: idx_client_event_logs_event; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_client_event_logs_event ON public.client_event_logs USING btree (event, occurred_at DESC);


--
-- Name: idx_client_event_logs_telegram_id; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_client_event_logs_telegram_id ON public.client_event_logs USING btree (telegram_id, occurred_at DESC);


--
-- Name: idx_engagement_tid_sent; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_engagement_tid_sent ON public.engagement_log USING btree (telegram_id, sent_at DESC);


--
-- Name: idx_engagement_tid_type_ref; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_engagement_tid_type_ref ON public.engagement_log USING btree (telegram_id, type, reference_id);


--
-- Name: idx_event_bookings_event; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_event_bookings_event ON public.event_bookings USING btree (event_id);


--
-- Name: idx_event_bookings_one_active_per_user; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE UNIQUE INDEX idx_event_bookings_one_active_per_user ON public.event_bookings USING btree (event_id, telegram_id) WHERE (((status)::text = 'confirmed'::text) AND (idempotency_key IS NULL));


--
-- Name: idx_event_bookings_reminder_pending; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_event_bookings_reminder_pending ON public.event_bookings USING btree (event_id, telegram_id) WHERE (((status)::text = 'confirmed'::text) AND (reminder_sent_at IS NULL));


--
-- Name: idx_event_bookings_user; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_event_bookings_user ON public.event_bookings USING btree (telegram_id, created_at DESC);


--
-- Name: idx_event_photos_event_order; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_event_photos_event_order ON public.event_photos USING btree (event_id, display_order);


--
-- Name: idx_events_public; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_events_public ON public.events USING btree (is_public, starts_at);


--
-- Name: idx_events_starts_at; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_events_starts_at ON public.events USING btree (starts_at);


--
-- Name: idx_fraud_events_created_at; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_fraud_events_created_at ON public.order_fraud_events USING btree (created_at DESC);


--
-- Name: idx_fraud_events_telegram_id_created; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_fraud_events_telegram_id_created ON public.order_fraud_events USING btree (telegram_id, created_at DESC) WHERE (telegram_id IS NOT NULL);


--
-- Name: idx_game_high_scores_score; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_game_high_scores_score ON public.game_high_scores USING btree (high_score DESC);


--
-- Name: idx_garden_plants_is_completed; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_garden_plants_is_completed ON public.garden_plants USING btree (is_completed);


--
-- Name: idx_garden_plants_reminder_sent_at; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_garden_plants_reminder_sent_at ON public.garden_plants USING btree (user_id, reminder_sent_at);


--
-- Name: idx_garden_plants_streak; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_garden_plants_streak ON public.garden_plants USING btree (user_id, streak, max_streak) WHERE ((is_completed = false) AND (harvested_at IS NULL));


--
-- Name: idx_garden_plants_user_id; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_garden_plants_user_id ON public.garden_plants USING btree (user_id);


--
-- Name: idx_garden_rewards_expires_at; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_garden_rewards_expires_at ON public.garden_rewards USING btree (expires_at);


--
-- Name: idx_garden_rewards_expiry_nudge; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_garden_rewards_expiry_nudge ON public.garden_rewards USING btree (user_id, expires_at) WHERE (is_used = false);


--
-- Name: idx_garden_rewards_is_used; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_garden_rewards_is_used ON public.garden_rewards USING btree (is_used);


--
-- Name: idx_garden_rewards_user_id; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_garden_rewards_user_id ON public.garden_rewards USING btree (user_id);


--
-- Name: idx_group_fact_posts_hash; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_group_fact_posts_hash ON public.group_fact_posts USING btree (content_hash);


--
-- Name: idx_group_fact_posts_posted; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_group_fact_posts_posted ON public.group_fact_posts USING btree (posted_at DESC);


--
-- Name: idx_hunt_checkpoints_hunt_id; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_hunt_checkpoints_hunt_id ON public.hunt_checkpoints USING btree (hunt_id);


--
-- Name: idx_hunt_checkpoints_qr_token; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_hunt_checkpoints_qr_token ON public.hunt_checkpoints USING btree (qr_token);


--
-- Name: idx_idempotency_keys_created_at; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_idempotency_keys_created_at ON public.order_idempotency_keys USING btree (created_at);


--
-- Name: idx_lab_certificates_strain_id; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_lab_certificates_strain_id ON public.lab_certificates USING btree (strain_id);


--
-- Name: idx_lab_certificates_tested_at; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_lab_certificates_tested_at ON public.lab_certificates USING btree (tested_at DESC);


--
-- Name: idx_loyalty_idempotency_keys_created_at; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_loyalty_idempotency_keys_created_at ON public.loyalty_idempotency_keys USING btree (created_at);


--
-- Name: idx_loyalty_profiles_manager; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_loyalty_profiles_manager ON public.loyalty_profiles USING btree (manager_telegram_id);


--
-- Name: idx_manager_commissions_manager; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_manager_commissions_manager ON public.manager_commissions USING btree (manager_id);


--
-- Name: idx_manager_payouts_manager; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_manager_payouts_manager ON public.manager_payouts USING btree (manager_id);


--
-- Name: idx_notification_queue_pending; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_notification_queue_pending ON public.notification_queue USING btree (scheduled_at, attempts) WHERE (processed_at IS NULL);


--
-- Name: idx_orders_created_at; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_orders_created_at ON public.orders USING btree (created_at DESC);


--
-- Name: idx_orders_status; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_orders_status ON public.orders USING btree (status);


--
-- Name: idx_orders_telegram_id; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_orders_telegram_id ON public.orders USING btree (telegram_id);


--
-- Name: idx_pirate_quest_prizes_outstanding; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_pirate_quest_prizes_outstanding ON public.pirate_quest_prizes USING btree (issued_at) WHERE (redeemed_at IS NULL);


--
-- Name: idx_pirate_quest_progress_telegram; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_pirate_quest_progress_telegram ON public.pirate_quest_progress USING btree (telegram_id);


--
-- Name: idx_pirate_quest_stages_active_order; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_pirate_quest_stages_active_order ON public.pirate_quest_stages USING btree (stage_order) WHERE is_active;


--
-- Name: idx_profile_quest_entries_quest; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_profile_quest_entries_quest ON public.profile_quest_entries USING btree (quest_id);


--
-- Name: idx_profile_quest_progress_player_quest; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_profile_quest_progress_player_quest ON public.profile_quest_progress USING btree (telegram_id, quest_id, completed_at);


--
-- Name: idx_profile_quest_stages_active_order; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_profile_quest_stages_active_order ON public.profile_quest_stages USING btree (quest_id, stage_order) WHERE is_active;


--
-- Name: idx_profile_quests_published_order; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_profile_quests_published_order ON public.profile_quests USING btree (sort_order, id) WHERE is_published;


--
-- Name: idx_promo_deliveries_telegram_id; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_promo_deliveries_telegram_id ON public.promo_deliveries USING btree (telegram_id);


--
-- Name: idx_promo_posts_drafted; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_promo_posts_drafted ON public.promo_posts USING btree (drafted_at DESC);


--
-- Name: idx_referral_events_referred_id; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_referral_events_referred_id ON public.referral_events USING btree (referred_id);


--
-- Name: idx_referral_events_referrer_id; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_referral_events_referrer_id ON public.referral_events USING btree (referrer_id);


--
-- Name: idx_referral_events_status; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_referral_events_status ON public.referral_events USING btree (status);


--
-- Name: idx_share_events_content; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_share_events_content ON public.share_events USING btree (content_kind, content_id);


--
-- Name: idx_share_events_source; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_share_events_source ON public.share_events USING btree (source, shared_at DESC);


--
-- Name: idx_share_events_user; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_share_events_user ON public.share_events USING btree (telegram_id, shared_at DESC);


--
-- Name: idx_stars_idempotency_created; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_stars_idempotency_created ON public.stars_idempotency_keys USING btree (created_at);


--
-- Name: idx_stars_transactions_external; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_stars_transactions_external ON public.stars_transactions USING btree (external_tx_id) WHERE (external_tx_id IS NOT NULL);


--
-- Name: idx_stars_transactions_user_created; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_stars_transactions_user_created ON public.stars_transactions USING btree (telegram_id, created_at DESC);


--
-- Name: idx_strain_reviews_approved_created; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_strain_reviews_approved_created ON public.strain_reviews USING btree (approved, created_at DESC);


--
-- Name: idx_strain_reviews_order_id; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_strain_reviews_order_id ON public.strain_reviews USING btree (order_id);


--
-- Name: idx_strain_reviews_strain_id; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_strain_reviews_strain_id ON public.strain_reviews USING btree (strain_id);


--
-- Name: idx_strains_is_available; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_strains_is_available ON public.strains USING btree (is_available);


--
-- Name: idx_strains_is_best_seller; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_strains_is_best_seller ON public.strains USING btree (is_best_seller) WHERE (is_best_seller = true);


--
-- Name: idx_strains_is_new_arrival; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_strains_is_new_arrival ON public.strains USING btree (is_new_arrival) WHERE (is_new_arrival = true);


--
-- Name: idx_strains_promotions; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_strains_promotions ON public.strains USING btree (is_strain_of_day DESC, is_new_arrival DESC, is_best_seller DESC, discount_active DESC, display_order, name);


--
-- Name: idx_strains_sale_active; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_strains_sale_active ON public.strains USING btree (sale_active) WHERE (sale_active = true);


--
-- Name: idx_strains_strain_of_day; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_strains_strain_of_day ON public.strains USING btree (is_strain_of_day);


--
-- Name: idx_user_achievements_user; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_user_achievements_user ON public.user_achievements USING btree (telegram_id, unlocked_at DESC);


--
-- Name: idx_user_hunt_progress_user; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_user_hunt_progress_user ON public.user_hunt_progress USING btree (telegram_id, hunt_id);


--
-- Name: idx_user_stars_balance; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX idx_user_stars_balance ON public.user_stars USING btree (balance);


--
-- Name: location_quest_locations_slug_uniq; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE UNIQUE INDEX location_quest_locations_slug_uniq ON public.location_quest_locations USING btree (slug) WHERE (slug IS NOT NULL);


--
-- Name: message_history_chat_idx; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX message_history_chat_idx ON public.message_history USING btree (chat_id, created_at DESC);


--
-- Name: message_history_user_idx; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX message_history_user_idx ON public.message_history USING btree (user_id, created_at DESC);


--
-- Name: user_quest_progress_telegram_idx; Type: INDEX; Schema: public; Owner: woody_bot
--

CREATE INDEX user_quest_progress_telegram_idx ON public.user_quest_progress USING btree (telegram_id);


--
-- Name: bike_service_records bike_service_records_bike_unit_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.bike_service_records
    ADD CONSTRAINT bike_service_records_bike_unit_id_fkey FOREIGN KEY (bike_unit_id) REFERENCES public.bike_units(id) ON DELETE CASCADE;


--
-- Name: bike_units bike_units_bike_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.bike_units
    ADD CONSTRAINT bike_units_bike_id_fkey FOREIGN KEY (bike_id) REFERENCES public.bikes(id) ON DELETE CASCADE;


--
-- Name: cart_items cart_items_cart_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_cart_id_fkey FOREIGN KEY (cart_id) REFERENCES public.carts(id) ON DELETE CASCADE;


--
-- Name: event_bookings event_bookings_event_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.event_bookings
    ADD CONSTRAINT event_bookings_event_id_fkey FOREIGN KEY (event_id) REFERENCES public.events(id) ON DELETE CASCADE;


--
-- Name: event_comments event_comments_event_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.event_comments
    ADD CONSTRAINT event_comments_event_id_fkey FOREIGN KEY (event_id) REFERENCES public.events(id) ON DELETE CASCADE;


--
-- Name: event_comments event_comments_parent_comment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.event_comments
    ADD CONSTRAINT event_comments_parent_comment_id_fkey FOREIGN KEY (parent_comment_id) REFERENCES public.event_comments(id) ON DELETE CASCADE;


--
-- Name: event_photos event_photos_event_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.event_photos
    ADD CONSTRAINT event_photos_event_id_fkey FOREIGN KEY (event_id) REFERENCES public.events(id) ON DELETE CASCADE;


--
-- Name: event_quests event_quests_event_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.event_quests
    ADD CONSTRAINT event_quests_event_id_fkey FOREIGN KEY (event_id) REFERENCES public.events(id) ON DELETE CASCADE;


--
-- Name: events events_place_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.events
    ADD CONSTRAINT events_place_id_fkey FOREIGN KEY (place_id) REFERENCES public.places(id) ON DELETE SET NULL;


--
-- Name: lab_certificates lab_certificates_strain_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.lab_certificates
    ADD CONSTRAINT lab_certificates_strain_id_fkey FOREIGN KEY (strain_id) REFERENCES public.strains(id) ON DELETE CASCADE;


--
-- Name: pirate_quest_progress pirate_quest_progress_stage_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.pirate_quest_progress
    ADD CONSTRAINT pirate_quest_progress_stage_id_fkey FOREIGN KEY (stage_id) REFERENCES public.pirate_quest_stages(id) ON DELETE CASCADE;


--
-- Name: profile_quest_entries profile_quest_entries_quest_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.profile_quest_entries
    ADD CONSTRAINT profile_quest_entries_quest_id_fkey FOREIGN KEY (quest_id) REFERENCES public.profile_quests(id) ON DELETE CASCADE;


--
-- Name: profile_quest_progress profile_quest_progress_quest_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.profile_quest_progress
    ADD CONSTRAINT profile_quest_progress_quest_id_fkey FOREIGN KEY (quest_id) REFERENCES public.profile_quests(id) ON DELETE CASCADE;


--
-- Name: profile_quest_progress profile_quest_progress_stage_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.profile_quest_progress
    ADD CONSTRAINT profile_quest_progress_stage_id_fkey FOREIGN KEY (stage_id) REFERENCES public.profile_quest_stages(id) ON DELETE CASCADE;


--
-- Name: profile_quest_stages profile_quest_stages_quest_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.profile_quest_stages
    ADD CONSTRAINT profile_quest_stages_quest_id_fkey FOREIGN KEY (quest_id) REFERENCES public.profile_quests(id) ON DELETE CASCADE;


--
-- Name: quest_bookings quest_bookings_quest_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.quest_bookings
    ADD CONSTRAINT quest_bookings_quest_id_fkey FOREIGN KEY (quest_id) REFERENCES public.quests(id) ON DELETE CASCADE;


--
-- Name: strain_reviews strain_reviews_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.strain_reviews
    ADD CONSTRAINT strain_reviews_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE CASCADE;


--
-- Name: strain_reviews strain_reviews_strain_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.strain_reviews
    ADD CONSTRAINT strain_reviews_strain_id_fkey FOREIGN KEY (strain_id) REFERENCES public.strains(id) ON DELETE CASCADE;


--
-- Name: user_quest_progress user_quest_progress_location_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.user_quest_progress
    ADD CONSTRAINT user_quest_progress_location_id_fkey FOREIGN KEY (location_id) REFERENCES public.location_quest_locations(id) ON DELETE CASCADE;


--
-- Name: user_stars user_stars_telegram_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: woody_bot
--

ALTER TABLE ONLY public.user_stars
    ADD CONSTRAINT user_stars_telegram_id_fkey FOREIGN KEY (telegram_id) REFERENCES public.loyalty_profiles(telegram_id) ON DELETE CASCADE;


--
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: pg_database_owner
--

GRANT ALL ON SCHEMA public TO woody_bot;


--
-- PostgreSQL database dump complete
--

\unrestrict Dk0UdUZIvjHYK7NM3OnGzyIIfm4yuiknzXPGju8j22K46P65eBTKRuFzuAT9HAG

