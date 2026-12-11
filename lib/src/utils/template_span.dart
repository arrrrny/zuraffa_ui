/// The `${…}` placeholder grammar shared by the template renderer and the
/// screen-boundary validator.
///
/// A span opens at `${`, carries at least one content character, and ends at
/// the FIRST `}`: a brace or a quote inside the span is ordinary content. Both
/// consumers read this one pattern so the boundary cannot accept a template
/// the renderer reads differently.
library;

/// One `${…}` placeholder; group 1 is the span content.
final RegExp templatePlaceholder = RegExp(r'\$\{([^}]+)\}');
