// Require a settled, selected Cinder Sky still. Never estimate the length of an intro.
function matches(text, path) {
    try {
        const lines = text.trim().split("\n")
        if (lines.length !== 4 || lines[0] !== "ready" || lines[1] !== path) return false
        const source = JSON.parse(lines[2]), frame = JSON.parse(lines[3])
        return source.status === "ok" && source.media_ready === true &&
            source.source_path === path && source.source_kind === "still" && source.intro === false &&
            frame.status === "ok" && frame.ready === true && frame.kind === "still" && frame.path === path
    } catch (_) { return false }
}
function next(count, generation, started, enabled, ready) {
    if (!enabled) return 0
    if (generation !== started) return count
    return ready ? Math.min(count + 1, 3) : 0
}
