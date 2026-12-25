# Listing projection ownership (issue #168)

This document records the ownership decision the issue asked for: where the
seller-scoped listing projection currently living in `dart_web_scraper`
(`lib/src/engine/screen/`) belongs.

## The layer

| File | Contents |
|------|----------|
| `listing_intent.dart` | sealed `ListingIntent` (`RefreshListingIntent`, `HydrateListingPriceIntent`) |
| `listing_projection.dart` | `ListingScreenProjector`, `ListingScreens`, `ListingContractIds`, `ReviewedNativeContent` |
| `listing_view_models.dart` | `ListingGridEntry`, `OfferView`, `ListingDetailView`, `PriceFreshnessView` |
| `lens_binding.dart` | `SellerScope`, `SellerLens` |
| `contract_id.dart`, `intent_template.dart`, `localization.dart`, `projection_guard.dart`, `wire_violation.dart` | generic projection helpers |
| `ui_node.dart`, `ui_screen_document.dart`, `ui_patch_frame.dart` | a local copy of the v8 document AST |

## Decision

Two owners, split by what the code actually is:

1. **`zuraffa_ui` owns the generic UI document primitives** — the v8 AST
   (`UiNode`, `UiScreenDocument`, patch frames), binding URIs, contract ids,
   intent templates, localization keys, the projection guard and wire
   violations. This is tracked by `arrrrny/zuraffa_ui#167`, which also owns the
   public barrel that lets `dart_web_scraper` delete its local AST copy.
2. **`zik_zak` owns the seller-scoped listing projection** — `ListingIntent`
   and its variants, `ListingScreenProjector`, the listing view models,
   `SellerScope`/`SellerLens` and the seller-scoped `ListingContractIds`.

`zuraffa_ui` does not take the listing projection.

## Why `zik_zak`, not `zuraffa_ui`

- **Dependency direction.** The projection imports `package:dws_contract`
  (`SellerScope`, `ListingDocument`, `OfferSnapshot`, `PriceSnapshot`,
  `FreshnessPolicy`, `judgeFreshness`, `FreshnessVerdict`) and
  `package:dart_web_scraper` (`HydratePriceIntent`, the listing document
  family). `dws_contract` is part of the private scraper family and is pure
  Dart. `zuraffa_ui` is a public Flutter UI framework with no commerce domain;
  making it depend on the scraper contract would invert the dependency edge
  and put a private package under a public one.
- **Semantics.** Seller-scoped identity, the 15-minute price freshness window
  and price-hydration replay are ZikZak commerce semantics, not generic UI
  vocabulary. `arrrrny/dart_web_scraper#445` states the ruling directly:
  generic UI primitives belong in `zuraffa_ui`, ZikZak-specific projections
  belong in `zik_zak`.
- **The consumer already has both halves.** `zik_zak` depends on
  `zuraffa_ui` and on the `dart_web_scraper` family, and it already carries its
  own v8 UI host (`lib/src/v8/src/ui/`), which is the host the projection
  feeds. `zuraffa_ui` has no listing model, no seller concept and no scraper
  dependency to project from.
- **The scraper loses nothing by deleting it.** In `dart_web_scraper`,
  `listing_projection.dart` is imported only by the `screen.dart` barrel and
  the screen tests; the pure engine does not consume it.

## Follow-ups

| Work | Repo | Blocked by |
|------|------|------------|
| Export the projection types from the package barrel and have the v8 UI host build against them | `arrrrny/zik_zak` | `zuraffa_ui#167` for the AST primitives |
| Delete `lib/src/engine/screen/listing_*`, `lens_binding.dart` and their tests; keep no UI screen schemas | `arrrrny/dart_web_scraper` | `zuraffa_ui#167` and the `zik_zak` export |
| Publish the v8 AST/document primitives through a public barrel | `arrrrny/zuraffa_ui` | tracked by `#167` |

## Non-goals

- No commerce or seller model is added to `zuraffa_ui`.
- The generic helpers are not duplicated here: they land in `zuraffa_ui` under
  `#167`, once, and every consumer imports them from there.
