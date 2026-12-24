.pragma library

// Fuzzy search helpers for app launcher
// Wraps fuzzysort.js for multi-field fuzzy matching

var fuzzysort = null

function init() {
    if (!fuzzysort) {
        try {
            var m = import("fuzzysort.js")
            fuzzysort = m
        } catch (e) {
            print("[FuzzySearch] Failed to load fuzzysort.js:", e)
        }
    }
}

/**
 * Search apps using fuzzysort across multiple fields.
 * Returns scored results sorted by relevance.
 *
 * @param {list<var>} apps - Array of DesktopEntry objects
 * @param {string} query - Search query
 * @param {number} threshold - Min score threshold, default 0.15
 * @param {number} limit - Max results, default 100
 * @returns {list<var>} Array of {entry, score, nameHighlight, subtitle} objects
 */
function fuzzySearchApps(apps, query, threshold, limit) {
    init()
    threshold = threshold || 0.15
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

    // Build prepared targets with multiple searchable strings per app
    // Each target is a KeysResult with [name, combined]
    var targets = []
    for (var i = 0; i < apps.length; i++) {
        var e = apps[i]
        if (!e || !e.id || e.noDisplay || !e.name) continue

        var name = e.name || ""
        var combined = buildCombinedString(e)

        targets.push({
            obj: e,
            _name: fuzzysort.prepare(name),
            _combined: fuzzysort.prepare(combined)
        })
    }

    // Multi-key search: score is averaged across name + combined fields
    // This means matching in name alone is great, matching in categories/keywords still counts
    var results = fuzzysort.go(q, targets, {
        keys: ["_name", "_combined"],
        threshold: threshold,
        limit: limit
    })

    var scored = []
    for (var i = 0; i < results.length; i++) {
        var r = results[i]
        scored.push({
            entry: r.obj.obj,
            score: r.score,
            nameHighlight: fuzzysort.highlight(r.obj._name, "", " ", q),
            subtitle: buildSubtitle(r.obj.obj)
        })
    }

    // Already sorted by fuzzysort, but just in case
    scored.sort(function(a, b) { return b.score - a.score })
    return scored
}

/** Build a combined search string from an entry's searchable fields */
function buildCombinedString(entry) {
    var parts = [entry.name || ""]

    // Generic name (e.g., "Web Browser")
    if (entry.genericName) parts.push(entry.genericName)

    // Comment / description
    if (entry.comment) parts.push(entry.comment)

    // Categories (cleaned up for readability)
    if (entry.categories) {
        for (var i = 0; i < entry.categories.length; i++) {
            parts.push(cleanupCategory(entry.categories[i]))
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

/** Build a human-readable subtitle from an entry's genericName and categories */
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

/** Strip a category string to a readable label */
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
