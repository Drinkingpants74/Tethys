.pragma library

// Fuzzy search helpers for app launcher
// Standalone fuzzysort-like implementation

/**
 * Score how well `query` matches `target` (both lowercased).
 * Uses the same algorithm as fuzzysort:
 *   - Penalizes gaps between matched characters
 *   - Penalizes leading gaps
 *   - Rewards consecutive matches and matches at start
 * Returns a score in [0, 1]. Higher = better match.
 */
function fuzzyScore(query, target) {
    if (!target || !query) return 0

    var q = query
    var t = target
    var qi = 0
    var score = 0
    var consecutive = 0
    var lastMatch = -1

    for (var ti = 0; ti < t.length && qi < q.length; ti++) {
        if (t[ti] !== q[qi]) continue

        // Gap penalty: distance since last match
        if (lastMatch !== -1) {
            var gap = ti - lastMatch - 1
            // Exponential decay for gaps
            score -= gap * (1.0 / (1.0 + consecutive))
        }

        // Consecutive match bonus
        if (lastMatch === ti - 1) {
            consecutive++
        } else {
            consecutive = 1
        }

        // Leading gap penalty
        if (ti === 0) {
            score -= 0.1
        } else if (lastMatch === -1) {
            // First match — penalize by position
            score -= ti * 0.05
        }

        lastMatch = ti
        qi++
    }

    // If we didn't match all query characters, it's not a match
    if (qi < q.length) return 0

    // Normalize: base score on query length and consecutive matches
    // More consecutive chars = better
    var lengthFactor = Math.min(1.0, q.length / 5.0) // max at 5+ chars
    var consecBonus = consecutive > 0 ? Math.min(0.3, consecutive * 0.05) : 0

    score += lengthFactor + consecBonus
    // Clamp to [0, 1]
    return Math.max(0, Math.min(1, score))
}

/**
 * Find the approximate character positions where `query` matches `target`.
 * Returns array of indices in `target` that were matched.
 */
function fuzzyMatchPositions(query, target) {
    var qi = 0
    var positions = []
    for (var i = 0; i < target.length && qi < query.length; i++) {
        if (target[i] === query[qi]) {
            positions.push(i)
            qi++
        }
    }
    return positions
}

/**
 * Highlight matched characters in a string.
 * Wrapped with ** markers for display.
 */
function highlight(query, original) {
    var lowerOrig = original.toLowerCase()
    var lowerQ = query

    var positions = fuzzyMatchPositions(lowerQ, lowerOrig)
    if (positions.length === 0) return original

    var result = ""
    for (var i = 0; i < original.length; i++) {
        if (positions.indexOf(i) !== -1) {
            result += "**" + original[i] + "**"
        } else {
            result += original[i]
        }
    }
    return result
}

/**
 * Build a combined search string from an entry's searchable fields.
 */
function buildCombinedString(entry) {
    var parts = [entry.name || ""]

    // Generic name (e.g., "Web Browser")
    if (entry.genericName) parts.push(entry.genericName)

    // Comment / description
    if (entry.comment) parts.push(entry.comment)

    // Categories
    if (entry.categories) {
        for (var i = 0; i < entry.categories.length; i++) {
            parts.push(entry.categories[i])
        }
    }

    // Keywords
    if (entry.keywords) {
        for (var i = 0; i < entry.keywords.length; i++) {
            parts.push(entry.keywords[i])
        }
    }

    // ID / desktop file name
    if (entry.id) parts.push(entry.id)

    return parts.join(" ")
}

/**
 * Build a human-readable subtitle from an entry's genericName and categories
 */
function buildSubtitle(entry) {
    var parts = []
    if (entry.genericName && entry.genericName.length > 0) {
        parts.push(entry.genericName)
    }
    if (entry.categories && entry.categories.length > 0) {
        var maxCats = 3
        var count = Math.min(entry.categories.length, maxCats)
        for (var i = 0; i < count; i++) {
            parts.push(cleanupCategory(entry.categories[i]))
        }
        if (entry.categories.length > maxCats) {
            parts.push("...")
        }
    }
    return parts.join("  ")
}

/** Strip a category string to a readable label.
 *  e.g. "audiovideo" -> "Audio", "graphics" -> "Graphics" */
function cleanupCategory(cat) {
    if (!cat) return ""
    var clean = cat.replace(/-entry$/, "")
    var segments = clean.split(/[;\s_-]+/)
    if (segments.length > 0) {
        var last = segments[segments.length - 1]
        return last.charAt(0).toUpperCase() + last.slice(1)
    }
    return clean
}

/**
 * Score an app entry against a query.
 * Returns { score, nameHighlight } or null if below threshold.
 *
 * Searches: name, genericName, comment, categories, keywords, id
 */
function scoreEntry(entry, query) {
    var q = query.toLowerCase()

    // Score each field independently, take the best
    var fields = [
        entry.name || "",
        entry.genericName || "",
        entry.comment || "",
        entry.id || "",
        // categories and keywords are joined as individual tokens
        (entry.categories || []).join(" "),
        (entry.keywords || []).join(" ")
    ]

    // Also score the combined string
    var combined = buildCombinedString(entry)

    var bestScore = 0

    // Score name first — if name matches well, it dominates
    for (var i = 0; i < fields.length; i++) {
        var s = fuzzyScore(q, fields[i].toLowerCase())
        if (s > bestScore) bestScore = s
    }

    // Also score combined (all fields together as one string)
    var combinedScore = fuzzyScore(q, combined.toLowerCase())
    if (combinedScore > bestScore) bestScore = combinedScore

    return {
        score: bestScore,
        nameHighlight: bestScore > 0 ? highlight(q, entry.name || "") : entry.name
    }
}

/**
 * Search apps using multi-field fuzzy matching.
 * Returns scored results sorted by relevance.
 *
 * @param {list<var>} apps - Array of DesktopEntry objects
 * @param {string} query - Search query
 * @param {number} threshold - Min score threshold, default 0.1
 * @param {number} limit - Max results, default 100
 * @returns {list<var>} Array of {entry, score, nameHighlight, subtitle} objects
 */
function fuzzySearchApps(apps, query, threshold, limit) {
    threshold = threshold || 0.1
    limit = limit || 100

    // "Show all" mode
    if (!query || query.length < 1) {
        var all = []
        for (var i = 0; i < apps.length; i++) {
            var e = apps[i]
            if (e && e.id && !e.noDisplay && e.name) {
                all.push({
                    entry: e,
                    score: 0,
                    nameHighlight: e.name,
                    subtitle: buildSubtitle(e)
                })
            }
        }
        return all
    }

    var q = query.trim()

    // Score each app
    var scored = []
    for (var i = 0; i < apps.length; i++) {
        var e = apps[i]
        if (!e || !e.id || e.noDisplay || !e.name) continue

        var result = scoreEntry(e, q)
        if (result.score < threshold) continue

        scored.push({
            entry: e,
            score: result.score,
            nameHighlight: result.nameHighlight,
            subtitle: buildSubtitle(e)
        })
    }

    // Sort by score descending (best match first)
    scored.sort(function(a, b) { return b.score - a.score })
    return scored
}
