import SwiftUI

struct PopoverView: View {
    enum Tab: String, CaseIterable, Identifiable {
        case today = "今日"
        case rhythm = "节律"
        case practice = "修身"

        var id: String { rawValue }
    }

    var store: AlmanacStore
    var calendarService: CalendarService
    var onQuit: () -> Void

    @Binding var showsMore: Bool

    @State private var activeTab: Tab
    @State private var marketStore = MarketStore()
    @State private var weatherStore = WeatherStore()
    @Namespace private var tabNamespace

    private let settings = AppSettings.shared
    private let restManager = RestReminderManager.shared
    private let napManager = LunchNapManager.shared
    private let yijinjingManager = YiJinJingManager.shared
    private let musicManager = FocusMusicManager.shared

    static let width: CGFloat = 384

    init(
        store: AlmanacStore,
        calendarService: CalendarService,
        onQuit: @escaping () -> Void,
        showsMore: Binding<Bool>
    ) {
        self.store = store
        self.calendarService = calendarService
        self.onQuit = onQuit
        self._showsMore = showsMore

        let previewTab = ProcessInfo.processInfo.environment["TC_PREVIEW_TAB"]
        switch previewTab {
        case "rhythm": self._activeTab = State(initialValue: .rhythm)
        case "practice": self._activeTab = State(initialValue: .practice)
        default: self._activeTab = State(initialValue: .today)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            header

            Hairline(inset: 18)

            MonthGridView(
                cells: store.cells,
                leadingBlanks: store.leadingBlanks,
                selectedDay: store.selectedDay,
                todayDay: store.todayDay,
                month: store.key.month,
                onSelect: { store.select(day: $0) },
                badges: settings.showsUSMarket
                    ? marketStore.badges(year: store.key.year, month: store.key.month)
                    : [:]
            )
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 10)

            Hairline(inset: 18)

            tabBar

            Hairline(inset: 18)

            tabBody
                .padding(.horizontal, 18)
                .padding(.vertical, 10)

            Hairline(inset: 18)

            footer
        }
        .frame(width: Self.width)
        .background(OpticalBackdrop())
        .onAppear {
            refreshEvents()
            loadMarket()
            loadWeather()
        }
        .onChange(of: store.selectedDay) { _, _ in
            showsMore = false
            refreshEvents()
            loadMarket()
            loadWeather()
        }
        .onChange(of: store.key) { _, _ in
            showsMore = false
            refreshEvents()
            loadMarket()
            loadWeather()
        }
        .onChange(of: calendarService.isEnabled) { _, _ in
            refreshEvents()
        }
        .onChange(of: settings.showsUSMarket) { _, _ in
            loadMarket()
        }
        .onChange(of: settings.weatherCity) { _, _ in
            loadWeather()
        }
        .onChange(of: settings.showsWeather) { _, _ in
            loadWeather()
        }
        .onChange(of: calendarService.isRequesting) { _, requesting in
            if !requesting { refreshEvents() }
        }
    }

    // MARK: - 1. 极简编辑部顶栏

    private var header: some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    Text(String(format: "%02d", store.key.month))
                        .font(.system(size: 28, weight: .semibold))
                        .tracking(-1.0)
                        .monospacedDigit()
                        .foregroundStyle(Theme.divineInk)
                        .lineLimit(1)
                        .contentTransition(.numericText())

                    Text("/")
                        .font(.system(size: 15, weight: .light))
                        .foregroundStyle(Theme.textTertiary.opacity(0.55))

                    Text(store.yearName)
                        .font(.system(size: 13, weight: .medium, design: .monospaced))
                        .foregroundStyle(Theme.textTertiary)
                        .lineLimit(1)
                        .contentTransition(.numericText())
                }

                HStack(spacing: 5) {
                    Text(selectedDaySubtitle)
                        .font(.system(size: 11, weight: .regular))
                        .foregroundStyle(Theme.textSecondary)
                        .lineLimit(1)
                        .contentTransition(.numericText())

                    if settings.showsHolidayCountdown, let countdown = store.holidayCountdown {
                        Text("·")
                            .font(.system(size: 10))
                            .foregroundStyle(Theme.textTertiary)
                        Text(countdown)
                            .font(.system(size: 10.5, weight: .medium))
                            .foregroundStyle(Theme.accent)
                            .lineLimit(1)
                    }
                }
            }

            Spacer(minLength: 6)

            HStack(spacing: 2) {
                HoverIconButton(systemName: "chevron.left", size: 10.5, width: 22, height: 24, cornerRadius: 5, help: "上一月") {
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.80)) {
                        store.step(-1)
                    }
                }

                Button {
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.80)) {
                        store.goToday()
                    }
                } label: {
                    Text("今")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(store.isTodaySelected ? Theme.textTertiary : Theme.accent)
                        .padding(.horizontal, 6)
                        .frame(height: 24)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .pointerCursor()
                .help("回到今天")

                HoverIconButton(systemName: "chevron.right", size: 10.5, width: 22, height: 24, cornerRadius: 5, help: "下一月") {
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.80)) {
                        store.step(1)
                    }
                }

                menuButton
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 16)
        .padding(.bottom, 12)
    }

    private var selectedDaySubtitle: String {
        if let info = store.month.dayInfo(store.selectedDay) {
            return "\(info.lunar) · \(info.weekdayName)"
        }
        return store.monthName
    }

    private var menuButton: some View {
        Menu {
            Button("关于 gofree") { NSApplication.shared.orderFrontStandardAboutPanel(nil) }
            Divider()
            Button("退出 gofree") { onQuit() }
        } label: {
            HoverIconButtonLabel(systemName: "ellipsis", title: "更多操作", size: 10.5, width: 22, height: 24)
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .frame(width: 22)
        .help("更多操作")
        .accessibilityLabel("更多操作")
    }

    // MARK: - 2. 三态单焦点细线切换栏

    private var tabBar: some View {
        HStack(spacing: 0) {
            HStack(spacing: 22) {
                ForEach(Tab.allCases) { tab in
                    let isActive = activeTab == tab
                    Button {
                        withAnimation(.spring(response: 0.24, dampingFraction: 0.82)) {
                            activeTab = tab
                        }
                    } label: {
                        VStack(spacing: 0) {
                            Spacer(minLength: 0)
                            HStack(spacing: 4) {
                                Text(tab.rawValue)
                                    .font(.system(size: 12, weight: isActive ? .semibold : .medium))
                                    .foregroundStyle(isActive ? Theme.divineInk : Theme.textTertiary)
                                if hasLiveBadge(for: tab) {
                                    Circle()
                                        .fill(Theme.accent)
                                        .frame(width: 4, height: 4)
                                }
                            }
                            Spacer(minLength: 0)
                            ZStack {
                                Color.clear.frame(height: 1.5)
                                if isActive {
                                    Rectangle()
                                        .fill(Theme.accent)
                                        .frame(height: 1.5)
                                        .matchedGeometryEffect(id: "activeTabRule", in: tabNamespace)
                                }
                            }
                        }
                        .frame(height: 36)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .pointerCursor()
                }
            }

            Spacer(minLength: 8)

            Text(String(format: "%02d / %02d", store.selectedDay, max(1, store.cells.count)))
                .font(.system(size: 9.5, weight: .medium, design: .monospaced))
                .foregroundStyle(Theme.textTertiary)
                .contentTransition(.numericText())
        }
        .padding(.horizontal, 18)
    }

    private func hasLiveBadge(for tab: Tab) -> Bool {
        switch tab {
        case .today:
            return false
        case .rhythm:
            return restManager.activeSession != nil || napManager.isRunning || musicManager.isPlaying
        case .practice:
            return yijinjingManager.isRunning
        }
    }

    @ViewBuilder
    private var tabBody: some View {
        switch activeTab {
        case .today:
            todayPanel
        case .rhythm:
            rhythmPanel
        case .practice:
            ActionBar(
                yijinjingManager: yijinjingManager,
                onDivination: { DivinationWindow.open() },
                onYiJinJing: { YiJinJingWindow.open() }
            )
        }
    }

    private var todayPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let detail = store.detail, showsDetailCard(detail) {
                DayDetailView(
                    detail: detail,
                    showsMore: $showsMore,
                    market: settings.showsUSMarket ? marketStore.day : MarketDay(),
                    marketLoading: settings.showsUSMarket && marketStore.isLoading,
                    showsAlmanac: settings.showsAlmanacDetails
                )
            }

            if calendarService.isEnabled {
                if let detail = store.detail, showsDetailCard(detail) {
                    Hairline()
                }
                EventsSection(service: calendarService)
            }

            if (store.detail == nil || !showsDetailCard(store.detail!)) && !calendarService.isEnabled {
                Text("今日无特别事项")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.textTertiary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 6)
            }
        }
    }

    private var rhythmPanel: some View {
        VStack(spacing: 0) {
            RestLine(manager: restManager, onOpen: { RestWindow.open() })
            Hairline()
            LunchNapLine(manager: napManager, onOpen: { LunchNapWindow.open() })
            Hairline()
            MusicLine(manager: musicManager, onOpen: { MusicWindow.open() })
        }
    }

    // MARK: - 3. 克制底栏（单色天气 + 快捷图标）

    private var footer: some View {
        HStack(spacing: 8) {
            if settings.showsWeather {
                footerWeather
            } else {
                Text(store.key.title)
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundStyle(Theme.textTertiary)
            }

            Spacer(minLength: 8)

            HStack(spacing: 2) {
                HoverIconButton(systemName: "calendar.day.timeline.left", size: 11, width: 24, height: 24, cornerRadius: 5, help: "两月视图") {
                    ExpandedWindow.open(store: store, calendarService: calendarService)
                }
                HoverIconButton(systemName: "arrow.clockwise", size: 11, width: 24, height: 24, cornerRadius: 5, help: "刷新数据") {
                    store.reload()
                    loadMarket()
                    loadWeather()
                }
                HoverIconButton(systemName: "gearshape", size: 11, width: 24, height: 24, cornerRadius: 5, help: "设置") {
                    SettingsWindow.open(calendarService: calendarService)
                }
            }
        }
        .padding(.leading, 18)
        .padding(.trailing, 14)
        .frame(height: 38)
    }

    private var footerWeather: some View {
        HStack(spacing: 5) {
            Image(systemName: weatherStore.day?.symbol ?? "cloud")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(Theme.textSecondary)
                .accessibilityHidden(true)

            Text(verbatim: weatherTemp)
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .foregroundStyle(weatherStore.day == nil ? Theme.textTertiary : Theme.divineInk)
                .contentTransition(.numericText())

            Text(verbatim: weatherCaption)
                .font(.system(size: 10.5))
                .foregroundStyle(Theme.textSecondary)
                .lineLimit(1)
        }
    }

    private var weatherTemp: String {
        guard let day = weatherStore.day else { return weatherStore.isLoading ? "…" : "—" }
        if let t = day.temperature { return "\(Int(t.rounded()))°" }
        if let h = day.high { return "\(Int(h.rounded()))°" }
        return "—"
    }

    private var weatherCaption: String {
        guard let day = weatherStore.day else {
            return weatherStore.isLoading ? "获取天气" : settings.weatherCity
        }
        return "\(day.condition) · \(day.locationName)"
    }

    // MARK: - 数据加载

    private func refreshEvents() {
        guard calendarService.isEnabled else { return }
        let key = store.key
        let date = AlmanacEngine.makeDate(year: key.year, month: key.month, day: store.selectedDay)
        calendarService.refresh(for: date)
    }

    private func loadWeather() {
        guard settings.showsWeather else { return }
        let key = store.key
        let date = AlmanacEngine.makeDate(year: key.year, month: key.month, day: store.selectedDay)
        weatherStore.load(city: settings.weatherCity, date: date)
    }

    /// 卡片里一个可显示的内容都没有时就不画
    private func showsDetailCard(_ detail: DayDetailModel) -> Bool {
        !detail.festivals.isEmpty || settings.showsAlmanacDetails || settings.showsUSMarket
    }

    private func loadMarket() {
        guard settings.showsUSMarket else { return }
        let key = store.key
        let date = AlmanacEngine.makeDate(year: key.year, month: key.month, day: store.selectedDay)
        marketStore.load(for: date)
    }
}
