/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights resvered.
 */
package smartrefresh.utils

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import std.time.*

/**
 * Created on 2024/8/19
 */
class SmartRefreshEntry {
    let scroller: Scroller = Scroller()
    var headerHeight: Int32 = 150 //实际头部高度
    var footerHeight: Int32 = 0
    var initHeaderHeight: Int32 = 150 //标准头部高度
    var initFooterHeight: Int32 = 150
    var downY: Int32 = 0
    var scrollLocation: RefreshLocationEnum = RefreshLocationEnum.HEAD
    var refreshDuration: Int32 = 5000 //刷新态持续时间
    var toRefreshDuration: Int32 = 250 //
    var refreshTimeOut: Int32 = 0
    var refreshInterval: Int32 = 0
    var initValue: Bool = false
    var latestYOffset: Int32 = 0
    var refreshState: RefreshStateEnum = RefreshStateEnum.NONE //刷新状态
    var zIndex: Int32 = 2 //首部zIndex
    var backgroundColor: Color = Color.GRAY //主题色
    var lastRefreshTime: DateTime = DateTime.now() //上次刷新时间

    var refreshCallback: () -> Unit = {
        =>
    } //刷新时的回调

    //waveSwipe
    var downYOffset: Int32 = 0
    var fixedContent: Bool = true
    var waterDropYTopCoordinate: Int32 = 0
    var waterDropYMiddleCoordinate: Int32 = 400
    var waterDropYBottomCoordinate: Int32 = 600
    //class
    var timeShowState: Bool = true

    func getTimeShowState(): Bool {
        return this.timeShowState
    }

    func setTimeShowState(timeShowState: Bool): Unit {
        this.timeShowState = timeShowState
    }

    func getFixedContent(): Bool {
        return this.fixedContent
    }

    func setFixedContent(fixedContent: Bool): Unit {
        this.fixedContent = fixedContent
    }

    func getOffset(): Int32 { //下拉偏移量，标准为1
        if (this.headerHeight > this.initHeaderHeight) {
            return this.headerHeight / this.initHeaderHeight
        } else {
            return (this.headerHeight - this.latestYOffset) / this.initHeaderHeight
        }
    }

    func getLastRefreshTime(): DateTime { //获取上次刷新时间
        return this.lastRefreshTime
    }

    func setBackgroundColor(color: Color): Unit { //设置主题色
        this.backgroundColor = color
    }

    func setRefreshCallback(callback: () -> Unit): Unit { //设置刷新时的回调
        this.refreshCallback = callback
    }

    func getBackgroundColor(): Color {
        return this.backgroundColor
    }

    func setZIndex(zIndex: Int32): Unit {
        this.zIndex = zIndex
    }

    func getZIndex(): Int32 {
        return this.zIndex
    }

    func setNoInit(initValue: Bool): Unit {
        this.initValue = initValue
    }

    func setToRefreshDuration(toRefreshDuration: Int32): Unit {
        this.toRefreshDuration = toRefreshDuration
    }

    func getToRefreshDuration(): Int32 {
        return this.toRefreshDuration
    }

    func setRefreshDuration(refreshDuration: Int32): Unit {
        this.refreshDuration = refreshDuration
    }

    func getRefreshDuration(): Int32 {
        return this.refreshDuration
    }

    func setInitFooterHeight(initFooterHeight: Int32): Unit {
        this.initFooterHeight = initFooterHeight
    }

    func getInitFooterHeight(): Int32 {
        return this.initFooterHeight
    }

    func setInitHeaderHeight(initHeaderHeight: Int32): Unit {
        this.initHeaderHeight = initHeaderHeight
    }

    func getInitHeaderHeight(): Int32 {
        return this.initHeaderHeight
    }
}
