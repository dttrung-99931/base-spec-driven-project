# Architecture Layers Contract

Normative rules for every feature on this Flutter + GetX stack.

## Layers

| Layer | Location | May depend on | Must not |
| --- | --- | --- | --- |
| Screen / widget | `lib/features/<f>/screens`, `.../widgets` | Controller, models, shared widgets | Hive, concrete `*ServiceImpl`, raw DTOs in UI |
| Controller | `lib/features/<f>/controllers` (or feature root) | Abstract services, models, other controllers via DI | Persist directly; import Hive boxes |
| Service (abstract + impl) | `lib/features/<f>/services` or `lib/shared/services` | DTOs, storage / API clients | Controllers, screens |
| Model | `lib/features/<f>/models` or `lib/shared/models` | Freezed / domain types | Storage annotations as the primary API |
| DTO | `lib/features/<f>/dtos` or `lib/shared/dtos` | JSON / Hive adapters | Controllers, screens |

## Rules

1. **Unidirectional dependency:** Screen → Controller → Service. Services never import controllers or screens.
2. **DI via bindings:** Register deps in the feature `*_route.dart` `BindingsBuilder` (or global binding). Do not `new` services/controllers inside widgets.
3. **Either at the edge:** Services return `Either<AppError, T>`. Controllers use `handleServiceResult` from `BaseController`.
4. **DTO ↔ model:** Controllers map DTO → model; screens only see models / Rx fields.
5. **Shared vs feature-local:** Reuse `lib/shared/widgets` and `lib/shared/services` first. Feature widgets stay under that feature.
6. **Rx naming:** Observable fields end with `Rx`; expose non-Rx getters when needed.
7. **Localization:** Every user-visible string uses keys in both `en.dart` and `vi.dart` (see [ui-contract.md](ui-contract.md)).
8. **Designed for later sync:** Entities keep `id`, `updatedAt`, `isDirty` where persistence already does. Do not remove that seam.

See also: [ARCHITECTURE.md](../../ARCHITECTURE.md).
