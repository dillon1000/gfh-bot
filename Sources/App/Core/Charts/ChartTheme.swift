enum ChartTheme {
    static let font = "Inter, 'DejaVu Sans', sans-serif"
    static let background = "#0d0f13"
    static let card = "#16191f"
    static let border = "#262a33"
    static let text = "#f2f3f5"
    static let muted = "#8b919c"
    static let faint = "#5d636e"
    static let grid = "#252932"
    static let track = "#21252d"
    static let other = "#7c8290"
    static let palette = ["#5b8def", "#f59e42", "#ef5a5a", "#4cc38a", "#a77bf3", "#36c5d6", "#f0c544", "#ec6fb0", "#8fb339", "#e07b53"]

    static func color(_ index: Int) -> String {
        palette[index % palette.count]
    }
}
