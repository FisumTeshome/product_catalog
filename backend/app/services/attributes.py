from typing import Any

from app.core.errors import AppError
from app.models.category import CategoryAttribute


def validate_listing_attributes(
    attributes: dict[str, Any],
    definitions: list[CategoryAttribute],
    *,
    strict_required: bool = True,
) -> dict[str, Any]:
    """Validate and coerce dynamic listing JSONB attributes against category_attributes."""
    if not definitions:
        return {str(k): v for k, v in attributes.items() if v is not None and v != ""}

    defs_by_key = {d.key: d for d in definitions}
    cleaned: dict[str, Any] = {}
    errors: list[dict[str, str]] = []

    for key, raw_val in attributes.items():
        if raw_val is None or raw_val == "":
            continue
        defn = defs_by_key.get(key)
        if defn is None:
            # Allow extra descriptive keys only if short scalar values, or reject unknown keys
            errors.append(
                {"field": key, "message": f"Unknown attribute '{key}' for this category."}
            )
            continue

        if defn.field_type == "number":
            try:
                num = float(raw_val)
                cleaned[key] = int(num) if num.is_integer() else round(num, 2)
            except (TypeError, ValueError):
                errors.append({"field": key, "message": f"'{defn.label}' must be a valid number."})
        elif defn.field_type == "boolean":
            if isinstance(raw_val, bool):
                cleaned[key] = raw_val
            elif isinstance(raw_val, str) and raw_val.lower() in ("true", "false", "1", "0"):
                cleaned[key] = raw_val.lower() in ("true", "1")
            else:
                errors.append({"field": key, "message": f"'{defn.label}' must be true or false."})
        elif defn.field_type == "select":
            val_str = str(raw_val)
            allowed = [str(opt) for opt in (defn.options or [])]
            if allowed and val_str not in allowed:
                errors.append(
                    {
                        "field": key,
                        "message": f"'{defn.label}' must be one of: {', '.join(allowed)}.",
                    }
                )
            else:
                cleaned[key] = val_str
        else:  # text
            val_str = str(raw_val).strip()
            if len(val_str) > 120:
                errors.append(
                    {"field": key, "message": f"'{defn.label}' must be 120 characters or fewer."}
                )
            else:
                cleaned[key] = val_str

    if strict_required:
        for defn in definitions:
            if defn.is_required and defn.key not in cleaned:
                errors.append({"field": defn.key, "message": f"'{defn.label}' is required."})

    if errors:
        raise AppError(
            code="invalid_attributes",
            message="Listing attributes failed validation.",
            status_code=422,
            details=errors,
        )

    return cleaned
