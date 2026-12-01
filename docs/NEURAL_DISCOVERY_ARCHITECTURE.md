# Afrofemme Discovery Intelligence — Neural Recommendation Design

## Purpose
Help members discover relevant African stories, writers, creative work, prompts, events and community posts while preserving editorial control, safety and a healthy mix of voices. This is a recommendation system, not an automated editorial decision-maker.

## Current foundation
The application already has Supabase-backed member profiles, follows, community posts, reactions, replies, reposts, published stories, prompt/challenge entries, audio readings and literary events. The first release should use these existing records. Do not create a second identity graph or duplicate existing content tables.

## End-to-end pipeline

1. **Collect permitted signals** — follow edges, story/post opens, meaningful reading time, saves/reading-list actions, reactions, replies, reposts, event RSVPs, explicit topic preferences and "not interested" feedback. Do not use private message contents, sensitive profile inferences, or off-platform tracking.
2. **Normalize events** — record event type, member ID, content ID/type, timestamp and a small validated metadata object. Deduplicate retries and apply retention limits. Keep message bodies out of recommendation events.
3. **Build candidate pool** — combine followed writers, recent published content, related tags/topics, local literary events when a member explicitly chooses a location preference, and a controlled exploration pool for emerging writers.
4. **Apply hard eligibility filters** — published/visible content only; exclude hidden or removed content, blocked members, content the member has already dismissed, and anything the member is not authorized to see. Editorial status and RLS remain authoritative.
5. **Score candidates** — begin with a transparent weighted ranker. Example normalized score: 0.28 topic affinity + 0.22 follow relationship + 0.18 freshness + 0.12 meaningful engagement + 0.10 format preference + 0.10 exploration bonus. Weights are configuration, not claims of learned accuracy. Apply freshness decay and per-author frequency caps.
6. **Diversify the slate** — avoid showing many consecutive items from one author or format. Reserve a modest share for new writers and under-exposed work. Never let popularity alone determine distribution.
7. **Explain and serve** — return a reason such as "Because you follow this writer", "A topic you read", or "New voices". Provide chronological and Following feeds as user-controlled alternatives.
8. **Measure and improve** — track aggregate impressions, opens, meaningful reads, saves, hides, reports and return visits. Evaluate relevance, diversity, cold-start coverage, latency and negative feedback; do not optimize raw clicks alone.

## Neural network roadmap

### Phase A — transparent baseline (launch)
Use SQL candidate retrieval plus a deterministic weighted ranker in a server-side service. This is the correct cold-start baseline while the platform has limited interaction history. Log model version and score components for debugging. No model training or paid inference service is required.

### Phase B — learned representations (after sufficient consented data)
Train two compact embedding towers:
- **Member tower:** opted-in topic interests, followed-author IDs, coarse content-format preferences and aggregated interaction history.
- **Content tower:** title/body text embedding, tags, content type, author embedding and publication age.

The towers produce member and content vectors; approximate-nearest-neighbor retrieval supplies candidates. A small ranking model then combines similarity with freshness, relationship, quality, diversity and safety features. Use time-based train/validation/test splits and compare against Phase A before rollout.

### Phase C — contextual reranker
Only after offline and online evaluation: a lightweight neural reranker can estimate the probability of a meaningful read/save, with explicit diversity and exposure constraints outside the model. Use a shadow deployment first, then a small opt-in cohort and a kill switch.

## Data and privacy boundaries
- Never train on private direct messages or infer sensitive traits.
- Do not infer race, religion, health, sexuality, political beliefs or other sensitive characteristics.
- Treat block, report, hide and editorial moderation signals as hard constraints or negative feedback, not engagement opportunities.
- Keep RLS and existing editorial visibility rules authoritative; recommendation code must not bypass them.
- Support delete/export workflows for event data and document retention.
- Keep a chronological feed and Following feed available; recommendations must not be compulsory.

## Initial event contract
Recommended event types: `content_impression`, `content_open`, `meaningful_read`, `save`, `reaction`, `reply`, `repost`, `hide`, `report`, `follow`, `unfollow`, `event_rsvp`, `topic_preference_set`.
Each event should include `id`, `member_id`, `content_id` (nullable for profile events), `content_type`, `event_type`, `occurred_at`, `schema_version`. Avoid storing message content, raw search queries, or unnecessary device identifiers.

## Release gates
1. Existing production build succeeds.
2. Database migration is reviewed and applied only after explicit verification; no production schema changes in the design-only phase.
3. Unit tests cover eligibility, block exclusions, freshness, author caps, diversity and cold-start behavior.
4. Integration tests confirm RLS and unpublished/hidden content never leaks into recommendations.
5. Baseline ranker is compared to chronological feed using aggregate quality and diversity metrics.
6. Feature flag and rollback path are verified before enabling recommendations for members.

## Non-goals for the first release
No black-box "AI decides what you see", no private-message analysis, no paid model dependency, no automatic moderation decisions, and no claim that a neural model is trained before sufficient high-quality interaction data exists.

## Implemented baseline status — 7 November 2026

The current `/discover` route is a deterministic, server-rendered story ranker, not a neural model. Its initial score is:

- 0.28 category affinity, inferred only from the member's own saved, liked and meaningfully read published stories.
- 0.22 followed-writer relationship.
- 0.18 freshness decay over a 60-day window.
- 0.12 normalized aggregate public likes and visible comments.
- 0.20 exploration bonus for stories the member has not already saved, liked or meaningfully read.

The first release uses existing `bookmarks`, `story_likes`, `reading_history`, `follows`, published `stories`, and aggregate public engagement. It does not use private messages, raw search queries, sensitive profile inferences or off-platform tracking. It applies a symmetric member-block exclusion and limits the first eight recommendations to at most two stories per writer. The feed's chronological and Following views remain available as alternatives.

There is not yet enough activity to evaluate relevance or train embeddings: the production snapshot on 7 November 2026 showed no published stories, follows, bookmarks, reading-history rows or story likes. No model accuracy or recommendation lift is claimed. Format preferences and a dedicated per-topic preference store are deferred until members can explicitly set them; a dedicated "not interested" control and a stored recommendations opt-out are also future work. Until those controls exist, members can avoid personalized ranking by using the chronological feed or Following view.

## Symmetric block enforcement — 1 December 2026
Member-facing feed, Sisters’ Circle, member-home recommendations, the signed-in homepage social/story surfaces and writer profiles apply the viewer’s block list before presenting content. If the block lookup fails, these surfaces fail closed: other members’ items are hidden and personalized recommendations are paused rather than treating an error as an empty block list. A writer blocked by the viewer has both community posts and published stories hidden on that viewer’s profile; a profile that has blocked the viewer is not shown to that viewer. These are application-level filters alongside the existing RLS policies; they do not make public published stories private to anonymous visitors.
