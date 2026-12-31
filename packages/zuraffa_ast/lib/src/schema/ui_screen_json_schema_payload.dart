// GENERATED CODE - DO NOT EDIT BY HAND.
// Source: schema/ui_screen_document.schema.json
// Regenerate: dart run scripts/export_ui_schema.dart

/// The UiScreenDocument JSON Schema, as canonical JSON text.
///
/// Decoded by `uiScreenJsonSchema()`; kept as text so the schema
/// stays readable and diffable exactly as the published file is.
const String uiScreenJsonSchemaJson = r'''
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "$id": "https://zuraffa.com/schema/ui_screen_document.schema.json",
  "title": "UiScreenDocument",
  "description": "The v8 dynamic-UI document: a screen envelope around a polymorphic UiNode tree. Exported from the AST so an LLM/MCP producer can generate a valid document on the first try. Readers negotiate schemaVersion 1..8 (UiScreenSchemaVersion); writers emit 8. Unknown optional fields are IGNORED by the tolerant reader and REJECTED by strict mode and by this schema, which describes canonical v8 output.",
  "type": "object",
  "additionalProperties": false,
  "required": [
    "screenId",
    "title",
    "schemaVersion",
    "root",
    "initialLocalParams"
  ],
  "properties": {
    "screenId": {
      "type": "string",
      "minLength": 1,
      "description": "Principal key of the document."
    },
    "title": {
      "type": "string"
    },
    "schemaVersion": {
      "type": "integer",
      "minimum": 1,
      "maximum": 8,
      "description": "Document protocol version. Writers emit 8; readers accept 1..8 and reject newer ones."
    },
    "root": {
      "$ref": "#/$defs/uiNode"
    },
    "initialLocalParams": {
      "type": "object",
      "description": "Inline JSON the document carries for itself: local:<jsonPointer> bindings and the initialLocalParams of a local: collection address it, so an agent can synthesize rows (e.g. scored criteria) without compiling an entity."
    }
  },
  "x-resource-limits": {
    "maxDepth": 32,
    "maxRawDepth": "maxDepth * 2 + 8",
    "maxNodes": 500,
    "maxCollectionSize": 200,
    "maxWireDepth": 64
  },
  "$defs": {
    "bindingUri": {
      "type": "string",
      "minLength": 1,
      "pattern": "^(?:store|store-query|ui|domain|local):.*$",
      "description": "A binding URI addressing one reactive source: store:<EntityType>/<principalKey>/<jsonPointer>, store-query:<EntityType>?where=...&sort=..., ui:<jsonPointer>, domain:<jsonPointer>, or local:<jsonPointer> for the document's own initialLocalParams. The grammar is parsed strictly at runtime (ZfaBindingUri)."
    },
    "uiStyle": {
      "type": "object",
      "additionalProperties": false,
      "description": "Presentation overrides. Values are theme-token names, never raw colors.",
      "properties": {
        "background": {
          "type": "string"
        },
        "foreground": {
          "type": "string"
        },
        "border": {
          "type": "string"
        },
        "radius": {
          "type": "number"
        },
        "flex": {
          "type": "integer"
        },
        "width": {
          "type": "number"
        },
        "height": {
          "type": "number"
        },
        "maxWidth": {
          "type": "number"
        },
        "margin": {
          "description": "A spacing token name or a length in logical pixels.",
          "oneOf": [
            {
              "type": "number"
            },
            {
              "type": "string"
            }
          ]
        },
        "alignment": {
          "type": "string"
        },
        "typography": {
          "type": "string"
        },
        "spacing": {
          "type": "string"
        },
        "breakpoints": {
          "$ref": "#/$defs/uiBreakpointStyles"
        }
      }
    },
    "uiBreakpointStyles": {
      "type": "object",
      "additionalProperties": false,
      "description": "Responsive UiStyle overrides keyed by breakpoint width class.",
      "properties": {
        "compact": {
          "$ref": "#/$defs/uiStyle"
        },
        "medium": {
          "$ref": "#/$defs/uiStyle"
        },
        "expanded": {
          "$ref": "#/$defs/uiStyle"
        }
      }
    },
    "uiNode": {
      "description": "The polymorphic v8 node. Exactly one nodeType variant matches.",
      "oneOf": [
        {
          "$ref": "#/$defs/zfa_column_node"
        },
        {
          "$ref": "#/$defs/zfa_row_node"
        },
        {
          "$ref": "#/$defs/zfa_stack_node"
        },
        {
          "$ref": "#/$defs/zfa_grid_node"
        },
        {
          "$ref": "#/$defs/zfa_card_node"
        },
        {
          "$ref": "#/$defs/zfa_scroll_node"
        },
        {
          "$ref": "#/$defs/zfa_wrap_node"
        },
        {
          "$ref": "#/$defs/zfa_tabs_node"
        },
        {
          "$ref": "#/$defs/zfa_accordion_node"
        },
        {
          "$ref": "#/$defs/zfa_responsive_scaffold_node"
        },
        {
          "$ref": "#/$defs/zfa_text_node"
        },
        {
          "$ref": "#/$defs/zfa_badge_node"
        },
        {
          "$ref": "#/$defs/zfa_image_node"
        },
        {
          "$ref": "#/$defs/zfa_price_tag_node"
        },
        {
          "$ref": "#/$defs/zfa_icon_node"
        },
        {
          "$ref": "#/$defs/zfa_progress_node"
        },
        {
          "$ref": "#/$defs/zfa_divider_node"
        },
        {
          "$ref": "#/$defs/zfa_spacer_node"
        },
        {
          "$ref": "#/$defs/zfa_avatar_node"
        },
        {
          "$ref": "#/$defs/zfa_alert_node"
        },
        {
          "$ref": "#/$defs/zfa_metric_node"
        },
        {
          "$ref": "#/$defs/zfa_rating_node"
        },
        {
          "$ref": "#/$defs/interactive_ui_node"
        },
        {
          "$ref": "#/$defs/collection_ui_node"
        },
        {
          "$ref": "#/$defs/slot_ui_node"
        },
        {
          "$ref": "#/$defs/async_boundary_ui_node"
        }
      ]
    },
    "zfa_column_node": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "contractId": {
          "type": "string",
          "minLength": 1,
          "pattern": "^\\S(?:.*\\S)?$",
          "description": "Stable contract identity; non-empty, no surrounding whitespace, unique across the document."
        },
        "visibleWhen": {
          "type": "string",
          "description": "Expression governing whether the node renders."
        },
        "style": {
          "$ref": "#/$defs/uiStyle"
        },
        "nodeType": {
          "const": "zfa_column_node"
        },
        "children": {
          "type": "array",
          "items": {
            "$ref": "#/$defs/uiNode"
          }
        },
        "gap": {
          "type": "number"
        },
        "flex": {
          "type": "integer"
        },
        "padding": {
          "type": "number"
        },
        "mainAxisAlignment": {
          "type": "string"
        },
        "crossAxisAlignment": {
          "type": "string"
        }
      },
      "required": [
        "contractId",
        "children"
      ]
    },
    "zfa_row_node": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "contractId": {
          "type": "string",
          "minLength": 1,
          "pattern": "^\\S(?:.*\\S)?$",
          "description": "Stable contract identity; non-empty, no surrounding whitespace, unique across the document."
        },
        "visibleWhen": {
          "type": "string",
          "description": "Expression governing whether the node renders."
        },
        "style": {
          "$ref": "#/$defs/uiStyle"
        },
        "nodeType": {
          "const": "zfa_row_node"
        },
        "children": {
          "type": "array",
          "items": {
            "$ref": "#/$defs/uiNode"
          }
        },
        "gap": {
          "type": "number"
        },
        "flex": {
          "type": "integer"
        },
        "padding": {
          "type": "number"
        },
        "mainAxisAlignment": {
          "type": "string"
        },
        "crossAxisAlignment": {
          "type": "string"
        }
      },
      "required": [
        "contractId",
        "children"
      ]
    },
    "zfa_stack_node": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "contractId": {
          "type": "string",
          "minLength": 1,
          "pattern": "^\\S(?:.*\\S)?$",
          "description": "Stable contract identity; non-empty, no surrounding whitespace, unique across the document."
        },
        "visibleWhen": {
          "type": "string",
          "description": "Expression governing whether the node renders."
        },
        "style": {
          "$ref": "#/$defs/uiStyle"
        },
        "nodeType": {
          "const": "zfa_stack_node"
        },
        "children": {
          "type": "array",
          "items": {
            "$ref": "#/$defs/uiNode"
          }
        },
        "gap": {
          "type": "number"
        },
        "flex": {
          "type": "integer"
        },
        "padding": {
          "type": "number"
        },
        "alignment": {
          "type": "string"
        },
        "fit": {
          "type": "string",
          "enum": [
            "contain",
            "cover",
            "fill",
            "fitWidth",
            "fitHeight",
            "none",
            "scaleDown"
          ]
        }
      },
      "required": [
        "contractId",
        "children"
      ]
    },
    "zfa_grid_node": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "contractId": {
          "type": "string",
          "minLength": 1,
          "pattern": "^\\S(?:.*\\S)?$",
          "description": "Stable contract identity; non-empty, no surrounding whitespace, unique across the document."
        },
        "visibleWhen": {
          "type": "string",
          "description": "Expression governing whether the node renders."
        },
        "style": {
          "$ref": "#/$defs/uiStyle"
        },
        "nodeType": {
          "const": "zfa_grid_node"
        },
        "crossAxisCount": {
          "type": "integer"
        },
        "mainAxisSpacing": {
          "type": "number"
        },
        "crossAxisSpacing": {
          "type": "number"
        },
        "childAspectRatio": {
          "type": "number"
        },
        "children": {
          "type": "array",
          "items": {
            "$ref": "#/$defs/uiNode"
          }
        },
        "gap": {
          "type": "number"
        },
        "flex": {
          "type": "integer"
        },
        "padding": {
          "type": "number"
        }
      },
      "required": [
        "contractId",
        "children"
      ]
    },
    "zfa_card_node": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "contractId": {
          "type": "string",
          "minLength": 1,
          "pattern": "^\\S(?:.*\\S)?$",
          "description": "Stable contract identity; non-empty, no surrounding whitespace, unique across the document."
        },
        "visibleWhen": {
          "type": "string",
          "description": "Expression governing whether the node renders."
        },
        "style": {
          "$ref": "#/$defs/uiStyle"
        },
        "nodeType": {
          "const": "zfa_card_node"
        },
        "elevation": {
          "type": "number"
        },
        "children": {
          "type": "array",
          "items": {
            "$ref": "#/$defs/uiNode"
          }
        },
        "gap": {
          "type": "number"
        },
        "flex": {
          "type": "integer"
        },
        "padding": {
          "type": "number"
        },
        "onTapIntent": {
          "type": "object"
        }
      },
      "required": [
        "contractId",
        "children"
      ]
    },
    "zfa_scroll_node": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "contractId": {
          "type": "string",
          "minLength": 1,
          "pattern": "^\\S(?:.*\\S)?$",
          "description": "Stable contract identity; non-empty, no surrounding whitespace, unique across the document."
        },
        "visibleWhen": {
          "type": "string",
          "description": "Expression governing whether the node renders."
        },
        "style": {
          "$ref": "#/$defs/uiStyle"
        },
        "nodeType": {
          "const": "zfa_scroll_node"
        },
        "axis": {
          "type": "string"
        },
        "children": {
          "type": "array",
          "items": {
            "$ref": "#/$defs/uiNode"
          }
        },
        "gap": {
          "type": "number"
        },
        "flex": {
          "type": "integer"
        },
        "padding": {
          "type": "number"
        }
      },
      "required": [
        "contractId",
        "children"
      ]
    },
    "zfa_wrap_node": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "contractId": {
          "type": "string",
          "minLength": 1,
          "pattern": "^\\S(?:.*\\S)?$",
          "description": "Stable contract identity; non-empty, no surrounding whitespace, unique across the document."
        },
        "visibleWhen": {
          "type": "string",
          "description": "Expression governing whether the node renders."
        },
        "style": {
          "$ref": "#/$defs/uiStyle"
        },
        "nodeType": {
          "const": "zfa_wrap_node"
        },
        "alignment": {
          "type": "string"
        },
        "crossAxisAlignment": {
          "type": "string"
        },
        "spacing": {
          "type": "number"
        },
        "runSpacing": {
          "type": "number"
        },
        "children": {
          "type": "array",
          "items": {
            "$ref": "#/$defs/uiNode"
          }
        },
        "gap": {
          "type": "number"
        },
        "flex": {
          "type": "integer"
        },
        "padding": {
          "type": "number"
        }
      },
      "required": [
        "contractId",
        "children"
      ]
    },
    "zfa_tabs_node": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "contractId": {
          "type": "string",
          "minLength": 1,
          "pattern": "^\\S(?:.*\\S)?$",
          "description": "Stable contract identity; non-empty, no surrounding whitespace, unique across the document."
        },
        "visibleWhen": {
          "type": "string",
          "description": "Expression governing whether the node renders."
        },
        "style": {
          "$ref": "#/$defs/uiStyle"
        },
        "nodeType": {
          "const": "zfa_tabs_node"
        },
        "labels": {
          "type": "array",
          "items": {
            "type": "string"
          }
        },
        "initialIndex": {
          "type": "integer"
        },
        "children": {
          "type": "array",
          "items": {
            "$ref": "#/$defs/uiNode"
          }
        },
        "gap": {
          "type": "number"
        },
        "flex": {
          "type": "integer"
        },
        "padding": {
          "type": "number"
        }
      },
      "required": [
        "contractId",
        "children"
      ]
    },
    "zfa_accordion_node": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "contractId": {
          "type": "string",
          "minLength": 1,
          "pattern": "^\\S(?:.*\\S)?$",
          "description": "Stable contract identity; non-empty, no surrounding whitespace, unique across the document."
        },
        "visibleWhen": {
          "type": "string",
          "description": "Expression governing whether the node renders."
        },
        "style": {
          "$ref": "#/$defs/uiStyle"
        },
        "nodeType": {
          "const": "zfa_accordion_node"
        },
        "labels": {
          "type": "array",
          "items": {
            "type": "string"
          }
        },
        "allowMultiple": {
          "type": "boolean"
        },
        "initialOpen": {
          "type": "array",
          "items": {
            "type": "integer"
          }
        },
        "children": {
          "type": "array",
          "items": {
            "$ref": "#/$defs/uiNode"
          }
        },
        "gap": {
          "type": "number"
        },
        "flex": {
          "type": "integer"
        },
        "padding": {
          "type": "number"
        }
      },
      "required": [
        "contractId",
        "children"
      ]
    },
    "zfa_responsive_scaffold_node": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "contractId": {
          "type": "string",
          "minLength": 1,
          "pattern": "^\\S(?:.*\\S)?$",
          "description": "Stable contract identity; non-empty, no surrounding whitespace, unique across the document."
        },
        "visibleWhen": {
          "type": "string",
          "description": "Expression governing whether the node renders."
        },
        "style": {
          "$ref": "#/$defs/uiStyle"
        },
        "nodeType": {
          "const": "zfa_responsive_scaffold_node"
        },
        "appBar": {
          "$ref": "#/$defs/uiNode"
        },
        "body": {
          "$ref": "#/$defs/uiNode"
        },
        "bottomBar": {
          "$ref": "#/$defs/uiNode"
        },
        "drawer": {
          "$ref": "#/$defs/uiNode"
        },
        "rail": {
          "$ref": "#/$defs/uiNode"
        },
        "children": {
          "type": "array",
          "items": {
            "$ref": "#/$defs/uiNode"
          }
        },
        "gap": {
          "type": "number"
        },
        "flex": {
          "type": "integer"
        },
        "padding": {
          "type": "number"
        }
      },
      "required": [
        "contractId",
        "children"
      ]
    },
    "zfa_text_node": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "contractId": {
          "type": "string",
          "minLength": 1,
          "pattern": "^\\S(?:.*\\S)?$",
          "description": "Stable contract identity; non-empty, no surrounding whitespace, unique across the document."
        },
        "visibleWhen": {
          "type": "string",
          "description": "Expression governing whether the node renders."
        },
        "style": {
          "$ref": "#/$defs/uiStyle"
        },
        "nodeType": {
          "const": "zfa_text_node"
        },
        "text": {
          "type": "string"
        },
        "bind": {
          "$ref": "#/$defs/bindingUri"
        },
        "template": {
          "type": "string"
        },
        "maxLines": {
          "type": "integer"
        },
        "overflow": {
          "type": "string"
        },
        "textAlign": {
          "type": "string"
        }
      },
      "required": [
        "contractId"
      ]
    },
    "zfa_badge_node": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "contractId": {
          "type": "string",
          "minLength": 1,
          "pattern": "^\\S(?:.*\\S)?$",
          "description": "Stable contract identity; non-empty, no surrounding whitespace, unique across the document."
        },
        "visibleWhen": {
          "type": "string",
          "description": "Expression governing whether the node renders."
        },
        "style": {
          "$ref": "#/$defs/uiStyle"
        },
        "nodeType": {
          "const": "zfa_badge_node"
        },
        "text": {
          "type": "string"
        },
        "bind": {
          "$ref": "#/$defs/bindingUri"
        },
        "variant": {
          "type": "string"
        }
      },
      "required": [
        "contractId"
      ]
    },
    "zfa_image_node": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "contractId": {
          "type": "string",
          "minLength": 1,
          "pattern": "^\\S(?:.*\\S)?$",
          "description": "Stable contract identity; non-empty, no surrounding whitespace, unique across the document."
        },
        "visibleWhen": {
          "type": "string",
          "description": "Expression governing whether the node renders."
        },
        "style": {
          "$ref": "#/$defs/uiStyle"
        },
        "nodeType": {
          "const": "zfa_image_node"
        },
        "bind": {
          "$ref": "#/$defs/bindingUri"
        },
        "src": {
          "type": "string"
        },
        "alt": {
          "type": "string"
        },
        "fit": {
          "type": "string",
          "enum": [
            "contain",
            "cover",
            "fill",
            "fitWidth",
            "fitHeight",
            "none",
            "scaleDown"
          ]
        },
        "width": {
          "type": "number"
        },
        "height": {
          "type": "number"
        },
        "size": {
          "type": "number"
        }
      },
      "required": [
        "contractId"
      ]
    },
    "zfa_price_tag_node": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "contractId": {
          "type": "string",
          "minLength": 1,
          "pattern": "^\\S(?:.*\\S)?$",
          "description": "Stable contract identity; non-empty, no surrounding whitespace, unique across the document."
        },
        "visibleWhen": {
          "type": "string",
          "description": "Expression governing whether the node renders."
        },
        "style": {
          "$ref": "#/$defs/uiStyle"
        },
        "nodeType": {
          "const": "zfa_price_tag_node"
        },
        "bind": {
          "$ref": "#/$defs/bindingUri"
        },
        "price": {
          "type": "number"
        },
        "compareAtPrice": {
          "type": "number"
        },
        "currency": {
          "type": "string"
        },
        "compareAtBind": {
          "$ref": "#/$defs/bindingUri"
        }
      },
      "required": [
        "contractId"
      ]
    },
    "zfa_icon_node": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "contractId": {
          "type": "string",
          "minLength": 1,
          "pattern": "^\\S(?:.*\\S)?$",
          "description": "Stable contract identity; non-empty, no surrounding whitespace, unique across the document."
        },
        "visibleWhen": {
          "type": "string",
          "description": "Expression governing whether the node renders."
        },
        "style": {
          "$ref": "#/$defs/uiStyle"
        },
        "nodeType": {
          "const": "zfa_icon_node"
        },
        "bind": {
          "$ref": "#/$defs/bindingUri"
        },
        "icon": {
          "type": "string"
        },
        "text": {
          "type": "string"
        },
        "variant": {
          "type": "string"
        },
        "size": {
          "type": "number"
        },
        "alt": {
          "type": "string"
        }
      },
      "required": [
        "contractId"
      ]
    },
    "zfa_progress_node": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "contractId": {
          "type": "string",
          "minLength": 1,
          "pattern": "^\\S(?:.*\\S)?$",
          "description": "Stable contract identity; non-empty, no surrounding whitespace, unique across the document."
        },
        "visibleWhen": {
          "type": "string",
          "description": "Expression governing whether the node renders."
        },
        "style": {
          "$ref": "#/$defs/uiStyle"
        },
        "nodeType": {
          "const": "zfa_progress_node"
        },
        "bind": {
          "$ref": "#/$defs/bindingUri"
        },
        "value": {
          "type": "number"
        },
        "indeterminate": {
          "type": "boolean"
        },
        "alt": {
          "type": "string"
        }
      },
      "required": [
        "contractId"
      ]
    },
    "zfa_divider_node": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "contractId": {
          "type": "string",
          "minLength": 1,
          "pattern": "^\\S(?:.*\\S)?$",
          "description": "Stable contract identity; non-empty, no surrounding whitespace, unique across the document."
        },
        "visibleWhen": {
          "type": "string",
          "description": "Expression governing whether the node renders."
        },
        "style": {
          "$ref": "#/$defs/uiStyle"
        },
        "nodeType": {
          "const": "zfa_divider_node"
        },
        "orientation": {
          "type": "string"
        },
        "thickness": {
          "type": "number"
        },
        "bind": {
          "type": "string"
        }
      },
      "required": [
        "contractId"
      ]
    },
    "zfa_spacer_node": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "contractId": {
          "type": "string",
          "minLength": 1,
          "pattern": "^\\S(?:.*\\S)?$",
          "description": "Stable contract identity; non-empty, no surrounding whitespace, unique across the document."
        },
        "visibleWhen": {
          "type": "string",
          "description": "Expression governing whether the node renders."
        },
        "style": {
          "$ref": "#/$defs/uiStyle"
        },
        "nodeType": {
          "const": "zfa_spacer_node"
        },
        "size": {
          "type": "number"
        },
        "bind": {
          "type": "string"
        }
      },
      "required": [
        "contractId"
      ]
    },
    "zfa_avatar_node": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "contractId": {
          "type": "string",
          "minLength": 1,
          "pattern": "^\\S(?:.*\\S)?$",
          "description": "Stable contract identity; non-empty, no surrounding whitespace, unique across the document."
        },
        "visibleWhen": {
          "type": "string",
          "description": "Expression governing whether the node renders."
        },
        "style": {
          "$ref": "#/$defs/uiStyle"
        },
        "nodeType": {
          "const": "zfa_avatar_node"
        },
        "src": {
          "type": "string"
        },
        "fallback": {
          "type": "string"
        },
        "size": {
          "type": "number"
        },
        "bind": {
          "type": "string"
        }
      },
      "required": [
        "contractId"
      ]
    },
    "zfa_alert_node": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "contractId": {
          "type": "string",
          "minLength": 1,
          "pattern": "^\\S(?:.*\\S)?$",
          "description": "Stable contract identity; non-empty, no surrounding whitespace, unique across the document."
        },
        "visibleWhen": {
          "type": "string",
          "description": "Expression governing whether the node renders."
        },
        "style": {
          "$ref": "#/$defs/uiStyle"
        },
        "nodeType": {
          "const": "zfa_alert_node"
        },
        "title": {
          "type": "string"
        },
        "text": {
          "type": "string"
        },
        "variant": {
          "type": "string"
        },
        "icon": {
          "type": "string"
        },
        "bind": {
          "type": "string"
        }
      },
      "required": [
        "contractId"
      ]
    },
    "zfa_metric_node": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "contractId": {
          "type": "string",
          "minLength": 1,
          "pattern": "^\\S(?:.*\\S)?$",
          "description": "Stable contract identity; non-empty, no surrounding whitespace, unique across the document."
        },
        "visibleWhen": {
          "type": "string",
          "description": "Expression governing whether the node renders."
        },
        "style": {
          "$ref": "#/$defs/uiStyle"
        },
        "nodeType": {
          "const": "zfa_metric_node"
        },
        "label": {
          "type": "string"
        },
        "value": {
          "type": "string"
        },
        "delta": {
          "type": "string"
        },
        "trend": {
          "type": "string"
        },
        "bind": {
          "type": "string"
        }
      },
      "required": [
        "contractId"
      ]
    },
    "zfa_rating_node": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "contractId": {
          "type": "string",
          "minLength": 1,
          "pattern": "^\\S(?:.*\\S)?$",
          "description": "Stable contract identity; non-empty, no surrounding whitespace, unique across the document."
        },
        "visibleWhen": {
          "type": "string",
          "description": "Expression governing whether the node renders."
        },
        "style": {
          "$ref": "#/$defs/uiStyle"
        },
        "nodeType": {
          "const": "zfa_rating_node"
        },
        "score": {
          "type": "number"
        },
        "maxScore": {
          "type": "number"
        },
        "count": {
          "type": "integer"
        },
        "bind": {
          "type": "string"
        }
      },
      "required": [
        "contractId"
      ]
    },
    "interactive_ui_node": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "contractId": {
          "type": "string",
          "minLength": 1,
          "pattern": "^\\S(?:.*\\S)?$",
          "description": "Stable contract identity; non-empty, no surrounding whitespace, unique across the document."
        },
        "visibleWhen": {
          "type": "string",
          "description": "Expression governing whether the node renders."
        },
        "style": {
          "$ref": "#/$defs/uiStyle"
        },
        "nodeType": {
          "const": "interactive_ui_node"
        },
        "enabled": {
          "type": "boolean"
        },
        "enabledWhen": {
          "type": "string"
        },
        "interactiveType": {
          "type": "string",
          "enum": [
            "button",
            "input",
            "toggle",
            "select",
            "slider"
          ]
        },
        "label": {
          "type": "string"
        },
        "bind": {
          "$ref": "#/$defs/bindingUri"
        },
        "valueType": {
          "type": "string",
          "enum": [
            "string",
            "double",
            "int",
            "bool",
            "dateTime"
          ]
        },
        "variant": {
          "type": "string"
        },
        "placeholder": {
          "type": "string"
        },
        "helperText": {
          "type": "string"
        },
        "options": {
          "type": "array",
          "items": {
            "type": "string"
          }
        },
        "min": {
          "type": "number"
        },
        "max": {
          "type": "number"
        },
        "step": {
          "type": "number"
        },
        "onTapIntent": {
          "type": "object"
        },
        "onSubmittedIntent": {
          "type": "object"
        }
      },
      "required": [
        "contractId",
        "enabled"
      ]
    },
    "collection_ui_node": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "contractId": {
          "type": "string",
          "minLength": 1,
          "pattern": "^\\S(?:.*\\S)?$",
          "description": "Stable contract identity; non-empty, no surrounding whitespace, unique across the document."
        },
        "visibleWhen": {
          "type": "string",
          "description": "Expression governing whether the node renders."
        },
        "style": {
          "$ref": "#/$defs/uiStyle"
        },
        "nodeType": {
          "const": "collection_ui_node"
        },
        "items": {
          "type": "array",
          "items": {
            "$ref": "#/$defs/uiNode"
          }
        },
        "collectionType": {
          "type": "string",
          "enum": [
            "listView",
            "dataTable"
          ]
        },
        "bind": {
          "$ref": "#/$defs/bindingUri"
        },
        "entityType": {
          "type": "string"
        },
        "itemTemplate": {
          "$ref": "#/$defs/uiNode"
        },
        "columns": {
          "type": "array",
          "items": {
            "type": "string"
          }
        },
        "sortIntent": {
          "type": "object"
        },
        "onRowTapIntent": {
          "type": "object"
        }
      },
      "required": [
        "contractId",
        "items"
      ]
    },
    "slot_ui_node": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "contractId": {
          "type": "string",
          "minLength": 1,
          "pattern": "^\\S(?:.*\\S)?$",
          "description": "Stable contract identity; non-empty, no surrounding whitespace, unique across the document."
        },
        "visibleWhen": {
          "type": "string",
          "description": "Expression governing whether the node renders."
        },
        "style": {
          "$ref": "#/$defs/uiStyle"
        },
        "nodeType": {
          "const": "slot_ui_node"
        },
        "slotName": {
          "type": "string",
          "minLength": 1
        },
        "slotParams": {
          "type": "object"
        }
      },
      "required": [
        "contractId",
        "slotName"
      ]
    },
    "async_boundary_ui_node": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "contractId": {
          "type": "string",
          "minLength": 1,
          "pattern": "^\\S(?:.*\\S)?$",
          "description": "Stable contract identity; non-empty, no surrounding whitespace, unique across the document."
        },
        "visibleWhen": {
          "type": "string",
          "description": "Expression governing whether the node renders."
        },
        "style": {
          "$ref": "#/$defs/uiStyle"
        },
        "nodeType": {
          "const": "async_boundary_ui_node"
        },
        "bind": {
          "$ref": "#/$defs/bindingUri"
        },
        "loadingNode": {
          "$ref": "#/$defs/uiNode"
        },
        "errorNode": {
          "$ref": "#/$defs/uiNode"
        },
        "contentNode": {
          "$ref": "#/$defs/uiNode"
        },
        "retryIntent": {
          "type": "object"
        }
      },
      "required": [
        "contractId",
        "bind"
      ]
    }
  }
}
''';
