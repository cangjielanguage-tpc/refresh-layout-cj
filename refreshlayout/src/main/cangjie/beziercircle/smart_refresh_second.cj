/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.beziercircle

import ohos.state_macro_manage.*
import ohos.hilog.*
import tpc.UIKit.component_utils.Size as ComponentSize
import tpc.UIKit.component_utils.Offset as ComponentOffset

@Component
public class SmartRefreshSecond {
    @Link
    var model: SmartRefreshSecondModel // model数据
    @BuilderParam
    var header: () -> Unit // 头部布局
    @BuilderParam
    var mainContent: () -> Unit // 内容布局
    @BuilderParam
    var footer: () -> Unit // 尾部布局

    @State
    var headerIsVisibleLoadMore: Bool = false // 头部布局是否显示 - true:显示布局，false：不显示布局
    @State
    var footerIsVisibleLoadMore: Bool = false // 尾部布局是否显示 - true:显示布局，false：不显示布局

//    @State
//    var isTop: Bool = false // 是否到顶部 - true:到顶部，false：没到顶部
//    @State
//    var isEnd: Bool = false // 是否到底部 - true:到底部，false：没到底部。

    @State
    var isHeader: Bool = true // 头部布局贝塞尔曲线绘制 - true:可以绘制，false：不可以绘制
    @State
    var isFooter: Bool = true // 尾部布局贝塞尔曲线绘制 - true:可以绘制，false：不可以绘制

//    var fristUpY: Float64 = 0.0 // 第一次按下记录的偏移量
//    var tmpfristYOffset: Float64 = 0.0 // 第一次滑动的竖直方向布局滑动偏移量

    var fristY: Float64 = 0.0 // 上次滑动偏移量
    var secondY: Float64 = 0.0 // 这次滑动偏移量

    var fristDragDirection: Bool = true // 上次滑动的滑动方向 - true:下拉，false:上拉
    var secondDragDirection: Bool = false // 这次滑动的滑动方向 - true:下拉，false:上拉

    var fristIsTop: Bool = false // 上次滑动前是否到达顶部
    var secondIsTop: Bool = false // 这次滑动后是否到达顶部

    var fristIsEnd: Bool = false // 上次滑动前是否到达底部
    var secondIsEnd: Bool = false // 这次滑动后是否到达底部

//    var flagTop: Bool = false // 到达顶部边界标识
//    var flagEnd: Bool = false // 到达底部边界标识

//    var topY: Float64 = 0.0 // 到达顶部边界偏移量
//    var endY: Float64 = 0.0 // 到达底部边界偏移量

//    var status: Int64 = 0 // 状态 - 0:顶部和底部布局都未出现，1:顶部布局出现，2:底部布局出现

    var topDownY: Float64 = 0.0 // 需要一直刷新的顶部偏移量，到顶部时不刷新
    var endDownY: Float64 = 0.0 // 需要一直刷新的底部偏移量，到底部时不刷新



    var tmpYOffset: Float64 = 0.0 // 每次滑动的竖直方向布局滑动偏移量 - 实时刷新

//    var allDragDirection: Bool = false // 整体滑动的滑动方向，相对于第一次按下的偏移量 - true:下拉，false:上拉
//    var fingerSlidingDistance: Float64 = 0.0 // 手指整体滑动的距离
//    var layoutSlidingDistance: Float64 = 0.0 // 布局整体滑动的距离
    // 滑动到顶部手指滑动了多少距离

    // 滑动到顶部布局滑动了多少距离

    // 滑动到底部手指滑动了多少距离

    // 滑动到底部布局滑动了多少距离
//    var topFingerSlidingDistance: Float64 = 0.0 // 到达顶部之后，手指整体滑动的距离
//    var topLayoutSlidingDistance: Float64 = 0.0 // 到达顶部之后，布局整体滑动的距离
//    var endFingerSlidingDistance: Float64 = 0.0 // 到达底部之后，手指整体滑动的距离
//    var endLayoutSlidingDistance: Float64 = 0.0 // 到达底部之后，布局整体滑动的距离


//    var allDragDirection: Bool = false // 每次滑动的滑动方向 - true:下拉，false:上拉
//    var allDragDirection: Bool = false // 每次滑动的滑动方向 - true:下拉，false:上拉
//    var allDragDirection: Bool = false // 每次滑动的滑动方向 - true:下拉，false:上拉

    var fristEnd: Float64 = -1.0 // 第一次到底部的偏移量
    var tmpY: Float64 = 0.0 // 触摸点相对于事件响应组件的左上角的Y坐标。
    var a = 0.0 // 记录从上拉变化成下拉点
    var b = 0.0 // 记录从下拉便化成上拉点
    var flagA = true //
    var flagB = true //

    var yOffset:Float64 = 0.0

    protected override func aboutToAppear() {
        if (model.initRefreshing) {
            //初始化刷新  头部允许刷新
            scrollerInit()
        }
    }

    func scrollerInit(): Unit {
        headerIsVisibleLoadMore = true // 头部布局显示
        if (isHeader) {
            isHeader = false // 不可以绘制
            model.refreshHeaderCallback() // 调用回调方法
        }
        model.headerHeight = model.initHeaderHeight // 头部布局高度设置成默认头部高度
        model.refreshState = 2 // 刷新状态更新 - 刷新中
        // 头部布局开始刷新
        model.topCallback(
            {
                =>
                // 刷新结束回调
                refreshClose()
            }
        )
    }

    func isVisible(b: Bool): Visibility {
        if (b) {
            Visibility.Visible
        } else {
            Visibility.None
        }
    }

    func build() {
        Column() {
            if (model.expand) {
                Text(model.titleName)
                    .width(100.percent)
                    .fontColor(model.titleTextColor)
                    .fontSize(model.titleTextSize)
                    .align(Alignment.Center)
                    .height(model.titleHeight)
                    .backgroundColor(model.titleBackgroundColor)
                    .textAlign(TextAlign.Center)
            }
            Column() {
                Stack(Alignment.Top) {
                    if (model.fixedContent) {
                        Flex() {
                            header()
                        }
                        .height(model.headerHeight)
                        .backgroundColor(model.getBackgroundColor())
                        .visibility(isVisible(headerIsVisibleLoadMore))
                        .zIndex(10)
                        .key("header_view1")
                    }
                    Scroll(model.scroller) {
                        Column() {
                            if (!model.fixedContent) {
                                Flex() {
                                    header()
                                }
                                .height(model.headerHeight)
                                .backgroundColor(model.getBackgroundColor())
                                .visibility(isVisible(headerIsVisibleLoadMore))
                                .key("header_view2")
                            }
                            Flex() {
                                mainContent()
                            }
                            Flex(FlexParams(alignItems: ItemAlign.Center, justifyContent: FlexAlign.Center)) {
                                footer()
                            }
                            .height(model.footerHeight)
                            .backgroundColor(model.backgroundColor)
                            .visibility(isVisible(footerIsVisibleLoadMore))
                            .key("footer_view")
                            if (model.expand) {
                                Text("")
                                    .width(100.percent)
                                    .height(model.titleHeight)
                            }
                        }
                    }
                    .scrollable(ScrollDirection.Vertical)
                    .scrollBar(BarState.Off)
                    .zIndex(5)
                    .onWillScroll({
                        xOffset,yOffset,scrollState,scrollSource =>
                            var y = yOffset
                            Hilog.error(0x0000, "BezierCircle", "-----------------model.fixedContent:${model.fixedContent},model.headerHeight:${model.headerHeight},yOffset:$${yOffset}")
                            if(model.fixedContent && model.headerHeight>0.0 && yOffset > 0.0 && model.refreshState == 1){
                                y = 0.0
                            }
                            return OffsetResult(xOffset,y)
                    })
                    .onTouch({event => touchEventFunction(event)})
                }
            }
            .width(100.percent)
        }
    }

    /**
     * 刷新结束，重置数据状态
     */
    func refreshClose() {
        model.refreshState = 0 // 刷新状态更新 - 初始状态未刷新
        model.headerHeight = 0.0 // 头部实际高度置为0
        headerIsVisibleLoadMore = false // 头部布局隐藏
        isHeader = true // 头部布局贝塞尔曲线可以绘制
        model.footerHeight = 0.0 // 尾部实际高度置为0
        footerIsVisibleLoadMore = false // 尾部布局隐藏
        isFooter = true // 尾部布局贝塞尔曲线可以绘制
    }

    /**
     * touch事件
     */
    func touchEventFunction(event: TouchEvent): Unit {
        tmpYOffset = model.scroller.currentOffset().yOffset // 每次滑动的竖直方向布局滑动偏移量 - 实时刷新
        match (event.eventType) {
            case TouchType.Down =>
                // 手指按下
                touchTypeDown(event)
            case TouchType.Move =>
                // 手指移动
                touchTypeMove(event)
            case TouchType.Up =>
                // 手指抬起
                touchTypeUp(event)
            case TouchType.Cancel => ()
            case TouchType.Unknown => ()
        }
    }

    /**
     * 手指按下
     */
    func touchTypeDown(event: TouchEvent) {
//        fristUpY = event.touches[0].y // 第一次按下记录的偏移量
        fristY = event.touches[0].y // 每次滑动前移动偏移量
        topDownY = event.touches[0].y // 需要一直刷新的顶部偏移量，到顶部时不刷新
        endDownY = event.touches[0].y // 需要一直刷新的底部偏移量，到底部时不刷新
    }

    // 头部出来
    // 底部出来
    //

    /**
     * 手指移动
     */
    func touchTypeMove(event: TouchEvent) {
        if (model.refreshState == 2) {
            // 正在刷新，直接返回不做任何操作
            return
        }
        let componentInfoFooter: ComponentInfo = getRectangleById("footer_view") // 底部布局大小、位置、平移缩放旋转及仿射矩阵属性信息
        // 顶部布局大小、位置、平移缩放旋转及仿射矩阵属性信息
        let componentInfoHeader: ComponentInfo = if(model.fixedContent){
            getRectangleById("header_view1")
        }else {
            getRectangleById("header_view2")
        }
        let localOffsetYFooter:Float64 = px2vp(componentInfoFooter.localOffset.y.px).getOrThrow().value// 底部布局相对于父组件竖直偏移量
        let localOffsetYHeader:Float64 = px2vp(componentInfoHeader.localOffset.y.px).getOrThrow().value // 顶部布局相对于父组件竖直偏移量
        let heightFooter:Float64 = px2vp(componentInfoFooter.size.height.px).getOrThrow().value // 底部布局高度
        let heightHeader:Float64 = px2vp(componentInfoHeader.size.height.px).getOrThrow().value // 顶部布局高度
        yOffset = localOffsetYFooter // 保存底部布局相对于父组件竖直偏移量
        if(heightFooter > 0.0){
            // 底部布局出来的状态
        }
        if(heightHeader > 0.0){
            // 头部布局出来的状态
        }
        // 判断是都滑动到顶部边界
        secondIsTop = if (tmpYOffset == 0.0) {
             true
        } else {
            false
        }
        secondIsEnd = model.scroller.isAtEnd() // 判断是否滑动到底部边界
        secondY = event.touches[0].y // 每次滑动后移动偏移量
        var h:Float64 = abs(secondY - fristY) // 两次滑动偏移量
        // 本次滑动的方向
        secondDragDirection = if((secondY - fristY) > 0.0){
            true
        }else{
            false
        }
        if(!secondIsEnd){
            if(heightFooter > 0.0){
                // 底部布局高度大于0
                secondIsEnd = true
            }
        }
        fristY = secondY // 重置移动偏移量数据
        fristIsTop = secondIsTop // 重置是否到顶部数据
        fristIsEnd = secondIsEnd // 重置是否到底部数据
        fristDragDirection = secondDragDirection // 重置拉动方向数据
        model.refreshState = 1 // 状态置为拖动状态
        if(secondDragDirection){
            // 下拉
            if(heightFooter <= 0.0 && !secondIsEnd){
                // 未出现底部布局的下拉
                if(heightHeader > 0.0 && secondIsTop){
                    // 顶部布局高度大于0，并且在顶部 - 顶部布局出来了并且持续下拉
                    let dragOffsetY = abs(secondY - topDownY)
                    if (dragOffsetY <= model.initHeaderHeight) {
                        model.headerHeight = dragOffsetY
                    }else {
                        model.headerHeight = model.initHeaderHeight + pow( dragOffsetY - model.initHeaderHeight, 0.8)
                    }
                    if (isHeader) {
                        isHeader = false // 不可以绘制
                        model.refreshHeaderCallback() // 调用回调方法
                    }
                }else if(heightHeader <= 0.0 && secondIsTop){
                    // 顶部布局高度小于等于0，并且在顶部 - 顶部布局刚出边界
                    topDownY = secondY
                    headerIsVisibleLoadMore = true // 显示顶部布局
                    model.headerHeight = 0.1
                }else if(heightHeader <= 0.0 && !secondIsTop){
                    // 顶部布局高度小于等于0，并且不在顶部 - 顶部布局未出现并且持续下拉
                    topDownY = secondY
                }else if(heightHeader > 0.0 && !secondIsTop){
                    // 顶部布局高度小于等于大于0，并且不在顶部 - 错误状态
                    model.headerHeight = 0.0 // 重置顶部高度
                    headerIsVisibleLoadMore = false // 隐藏顶部布局
                    topDownY = secondY
                }
            } else {
                // 出现底部布局的下拉
                model.footerHeight = if((model.footerHeight  - h) >=0.0 ){
                    model.footerHeight  - h
                }else {
                    0.0
                }
            }
        } else {
            // 上拉
            if(heightHeader <= 0.0 && !secondIsTop){
                // 未出现顶部布局的上拉
                if(heightFooter > 0.0 && secondIsEnd){
                    // 底部布局高度大于0，并且在底部 - 底部布局出来了并且持续上拉
                    let dragOffsetY = abs(secondY - endDownY)
                    if (dragOffsetY <= model.initFooterHeight) {
                        model.footerHeight = dragOffsetY
                    } else {
                        model.footerHeight = model.initFooterHeight + pow( dragOffsetY - model.initFooterHeight, 0.8)
                    }
                    if (isFooter) {
                        isFooter = false // 不可以绘制
                        model.refreshHeaderCallback() // 调用回调方法
                    }
                }else if(heightFooter <= 0.0 && secondIsEnd){
                    // 底部布局高度小于等于0，并且在底部 - 底部布局刚出边界
                    endDownY = secondY
                    footerIsVisibleLoadMore = true // 显示底部布局
                    model.footerHeight = 0.1
                }else if(heightFooter <= 0.0 && !secondIsEnd){
                    // 底部布局高度小于等于0，并且不在底部 - 底部布局未出现并且持续上拉
                    endDownY = secondY
                }else if(heightFooter > 0.0 && !secondIsEnd){
                    // 底部布局高度小于等于大于0，并且不在底部 - 错误状态
                    model.footerHeight = 0.0 // 重置底部高度
                    footerIsVisibleLoadMore = false // 隐藏底部布局
                    endDownY = secondY
                }
            } else {
                // 出现顶部布局的上拉
                model.headerHeight = if((model.headerHeight  - h)>=0.0 ){
                    model.headerHeight  - h
                }else {
                    0.0
                }
            }
        }


//        Hilog.error(0x0000, "BezierCircle", "-----------------heightFooter:${heightFooter},heightHeader:${heightHeader}")
//        Hilog.error(0x0000, "BezierCircle", "-----------------localOffsetYFooter:${localOffsetYFooter},localOffsetYHeader:${localOffsetYHeader}")

//        if(){
//
//        }
//
//        getRectangleById("header_view2")
//        let componentInfo: ComponentInfo = getRectangleById("footer_view")
//        if (model.refreshState == 2) {
//            // 正在刷新，直接返回不做任何操作
//            return
//        }
//        // 判断是都滑动到顶部边界
//        if (tmpYOffset == 0.0) {
//            secondIsTop = true
//        } else {
//            secondIsTop = false
//        }
//        // 判断是否滑动到底部边界
//        secondIsEnd = model.scroller.isAtEnd()
////        Hilog.error(0x0000, "BezierCircle", "-----------------secondIsTop:${secondIsTop},secondIsEnd:${secondIsEnd}")
//        secondY = event.touches[0].y // 每次滑动后移动偏移量
        // 本次滑动的方向
//        secondDragDirection = if((secondY - fristY) > 0.0){
//            true
//        }else{
//            false
//        }
//        Hilog.error(0x0000, "BezierCircle", "-----------------secondDragDirection:${secondDragDirection}")
//        fingerSlidingDistance = secondY - fristUpY // 整体滑动的距离
//        if(secondIsEnd){
//            fristEnd = tmpYOffset - model.headerHeight
//        }
//        Hilog.error(0x0000, "BezierCircle", "-----------------fristEnd:${fristEnd}")
//        if (fristDragDirection && secondDragDirection) {
//            // 上次是下拉，这次也是下拉
//            if(fristEnd >= 0.0 && fristEnd <= tmpYOffset){
//                secondIsEnd = true
//            }
//        } else if (fristDragDirection && !secondDragDirection) {
//            // 上次是下拉，这次是上拉
//            if(fristEnd >= 0.0 && !secondIsEnd && fristIsEnd){ // 底部状态上拉
//                // 上拉状态
//                secondIsEnd = true
//            }
//        } else if (!fristDragDirection && secondDragDirection) {
//            // 上次是上拉，这次是下拉
//            if(fristEnd >= 0.0 && fristEnd <= tmpYOffset){
//                secondIsEnd = true
//            }
//        } else if (!fristDragDirection && !secondDragDirection) {
//            // 上次是上拉，这次也是上拉
//            if(fristEnd >= 0.0 && !secondIsEnd && fristIsEnd){ // 底部持续下拉
//                // 上拉状态
//                secondIsEnd = true
//            }
//        }

//        Hilog.error(0x0000, "BezierCircle", "-----------------fristY:${fristY},fristIsTop:${fristIsTop},fristIsEnd:${fristIsEnd},fristDragDirection:${fristDragDirection}")
//        if (model.refreshState == 2) {
//            // 正在刷新，直接返回不做任何操作
//            return
//        } else {
//        model.refreshState = 1
//        if(secondDragDirection){
//            // 这次是下拉
////            dragDownDirection_Move(event)
//            if(secondIsTop && !secondIsEnd){
//                // 到顶部没到底部
//                let dragOffsetY = abs(secondY - topDownY)
//                if (dragOffsetY <= model.initHeaderHeight) {
//                    model.headerHeight = dragOffsetY
//                }else {
//                    model.headerHeight = model.initHeaderHeight + pow( dragOffsetY - model.initHeaderHeight, 0.8)
//                }
//                if (isHeader) {
//                    isHeader = false // 不可以绘制
//                    model.refreshHeaderCallback() // 调用回调方法
//                }
//                headerIsVisibleLoadMore = true
//                endDownY = secondY
//            }else if(!secondIsTop && secondIsEnd){
//                topDownY = secondY
//                let dragOffsetY = abs(secondY - endDownY)
//                if (dragOffsetY <= model.initFooterHeight) {
//                    model.footerHeight = dragOffsetY
//                } else {
//                    model.footerHeight = model.initFooterHeight + pow( dragOffsetY - model.initFooterHeight, 0.8)
//                }
//                if (isFooter) {
//                    isFooter = false // 不可以绘制
//                    model.refreshHeaderCallback() // 调用回调方法
//                }
//                footerIsVisibleLoadMore = true
//                topDownY = secondY
//            }else if(!secondIsTop && !secondIsEnd){
//                topDownY = secondY
//                endDownY = secondY
//            }else if(secondIsTop && secondIsEnd){
//                // 到顶部到底部
//            }
//        }else if(!secondDragDirection){
//            // 这次是上拉
//            if(secondIsTop && !secondIsEnd){
//                // 到顶部没到底部
//                endDownY = secondY
//                let dragOffsetY = abs(secondY - topDownY)
//                if (dragOffsetY <= model.initHeaderHeight) {
//                    model.headerHeight = dragOffsetY
//                }else {
//                    model.headerHeight = model.initHeaderHeight + pow( dragOffsetY - model.initHeaderHeight, 0.8)
//                }
//                if (isHeader) {
//                    isHeader = false // 不可以绘制
//                    model.refreshHeaderCallback() // 调用回调方法
//                }
//                headerIsVisibleLoadMore = true
//                endDownY = secondY
//            }else if(!secondIsTop && secondIsEnd){
//                // 到底部没到顶部
//                let dragOffsetY = abs(secondY - endDownY)
//                if (dragOffsetY <= model.initFooterHeight) {
//                    model.footerHeight = dragOffsetY
//                } else {
//                    model.footerHeight = model.initFooterHeight + pow( dragOffsetY - model.initFooterHeight, 0.8)
//                }
//                if (isFooter) {
//                    isFooter = false // 不可以绘制
//                    model.refreshHeaderCallback() // 调用回调方法
//                }
//                footerIsVisibleLoadMore = true
//                topDownY = secondY
//            }else if(!secondIsTop && !secondIsEnd){
//                endDownY = secondY
//                topDownY = secondY
//            }else if(secondIsTop && secondIsEnd){
//                // 到顶部到底部
//            }
////            dragUpDirection_Move(event)
//        }
//        }
//        if(secondDragDirection){
//            // 本次下拉
//            if(){
//
//            }
//        }else{
//            // 本次上拉
//        }
//        if (fristDragDirection && secondDragDirection) {
//            // 上次是下拉，这次也是下拉
//
//        } else if (fristDragDirection && !secondDragDirection) {
//            // 上次是下拉，这次是上拉
//        } else if (!fristDragDirection && secondDragDirection) {
//            // 上次是上拉，这次是下拉
//        } else if (!fristDragDirection && !secondDragDirection) {
//            // 上次是上拉，这次也是上拉
//        }
//        if (secondDragDirection && secondIsTop) {
//            dragDownDirection_Move(event) // 下拉刷新
//        } else if (secondDragDirection && secondIsEnd) {
//            dragUpDirection_Move(event) // 上拉加载
//        }

//        let y = event.touches[0].y // 记录移动之后的y轴坐标 - 触摸点相对于被触摸元素上边沿的Y坐标。
//        model.downYOffset = event.touches[0].y - model.downY // 滑动距离
//        // 记录滑动方向
//        model.dragDirection = if (model.downYOffset > 0.0) {
//            // 下拉
//            if (flagA) {
//            	a = event.touches[0].y
//                flagA = false
//                flagB = true
//            }
//            true
//        } else {
//            // 上拉
//            if (flagA) {
//            	b = event.touches[0].y
//                flagA = true
//                flagB = false
//            }
//            false
//        }

//        if (model.dragDirection && isTop) {
//            dragDownDirection_Move(event) // 下拉刷新
//        } else if (!model.dragDirection && isEnd) {
//            dragUpDirection_Move(event) // 上拉加载
//        }
    }

    /**
     * 手指抬起
     */
    func touchTypeUp(event: TouchEvent) {
        if(model.refreshState == 1){
            if (model.headerHeight < model.initHeaderHeight && model.footerHeight < model.initFooterHeight) {
                // 未滑动到指定位置
                refreshClose()
            } else if (model.headerHeight >= model.initHeaderHeight && model.footerHeight < model.initFooterHeight) {
                // 顶部刷新
                model.headerHeight = model.initHeaderHeight // 重置头部高度
                model.scroller.scrollEdge(Edge.Top)
                model.refreshState = 2 // 更改为刷新态
                headerIsVisibleLoadMore = true // 头部布局是否显示 - true:显示布局，false：不显示布局
                footerIsVisibleLoadMore = false // 尾部布局是否显示 - true:显示布局，false：不显示布局
                // 头部布局开始刷新
                model.topCallback(
                    {
                        =>
                        // 刷新结束回调
                        refreshClose()
                    }
                )
            } else if (model.headerHeight < model.initHeaderHeight && model.footerHeight >= model.initFooterHeight) {
                // 底部刷新
                model.footerHeight = model.initFooterHeight // 重置尾部高度
                model.scroller.scrollEdge(Edge.Bottom)
                model.refreshState = 2 // 更改为刷新态
                headerIsVisibleLoadMore = false // 头部布局是否显示 - true:显示布局，false：不显示布局
                footerIsVisibleLoadMore = true // 尾部布局是否显示 - true:显示布局，false：不显示布局
                // 尾部布局开始刷新
                model.bottomCallback(
                    {
                        =>
                        // 刷新结束回调
                        refreshClose()
                    }
                )
            } else if (model.headerHeight >= model.initHeaderHeight && model.footerHeight >= model.initFooterHeight) {
                // 错误状态
            }
        }
//        if (secondDragDirection) {
////            dragDownDirection_UP()
//            if (model.refreshState == 1) {
//                if (model.headerHeight < model.initHeaderHeight) {
//                    // 未下滑到指定位置则不刷新(头部高度小于默认高度)
//                    refreshClose()
//                } else {
//                    model.headerHeight = model.initHeaderHeight // 重置头部高度
//                    model.scroller.scrollEdge(Edge.Top)
//                    model.refreshState = 2 // 更改为刷新态
//                    headerIsVisibleLoadMore = true // 头部布局是否显示 - true:显示布局，false：不显示布局
//                    footerIsVisibleLoadMore = false // 尾部布局是否显示 - true:显示布局，false：不显示布局
//                    // 头部布局开始刷新
//                    model.topCallback(
//                        {
//                            =>
//                            // 刷新结束回调
//                            refreshClose()
//                        }
//                    )
//                }
//            }
//        } else {
////            dragUpDirection_UP()
//            Hilog.error(0x0000, "BezierCircle", "-----------------model.refreshState:${model.refreshState},model.footerHeight:${model.footerHeight}")
//            if (model.refreshState == 1) {
//                if (model.footerHeight < model.initFooterHeight) {
//                    // 未下滑到指定位置则不刷新
//                    refreshClose()
//                } else {
//                    model.footerHeight = model.initFooterHeight // 重置尾部高度
//                    model.scroller.scrollEdge(Edge.Bottom)
//                    model.refreshState = 2 // 更改为刷新态
//                    headerIsVisibleLoadMore = false // 头部布局是否显示 - true:显示布局，false：不显示布局
//                    footerIsVisibleLoadMore = true // 尾部布局是否显示 - true:显示布局，false：不显示布局
//                    // 尾部布局开始刷新
//                    model.bottomCallback(
//                        {
//                            =>
//                            // 刷新结束回调
//                            refreshClose()
//                        }
//                    )
//                }
//            }
//        }
    }

    /**
     * 下拉移动
     */
//    func dragDownDirection_Move(event: TouchEvent): Unit {
//        if(secondIsTop && !secondIsEnd){
//            // 到顶部没到底部
//            let dragOffsetY = abs(secondY - topDownY)
//            if (dragOffsetY <= model.initHeaderHeight) {
//                model.headerHeight = dragOffsetY
//            }else {
//                model.headerHeight = model.initHeaderHeight + pow( dragOffsetY - model.initHeaderHeight, 0.8)
//            }
//            if (isHeader) {
//                isHeader = false // 不可以绘制
//                model.refreshHeaderCallback() // 调用回调方法
//            }
//            headerIsVisibleLoadMore = true
//            endDownY = secondY
//        }else if(!secondIsTop && secondIsEnd){
//            topDownY = secondY
//            let dragOffsetY = abs(secondY - endDownY)
//            if (dragOffsetY <= model.initFooterHeight) {
//                model.footerHeight = dragOffsetY
//            } else {
//                model.footerHeight = model.initFooterHeight + pow( dragOffsetY - model.initFooterHeight, 0.8)
//            }
//            if (isFooter) {
//                isFooter = false // 不可以绘制
//                model.refreshHeaderCallback() // 调用回调方法
//            }
//            footerIsVisibleLoadMore = true
//            topDownY = secondY
//        }else if(!secondIsTop && !secondIsEnd){
//            topDownY = secondY
//            endDownY = secondY
//        }else if(secondIsTop && secondIsEnd){
//            // 到顶部到底部
//        }
//        match (model.refreshState) {
//            case 0 =>
//                // 初始值
//                model.refreshState = 1
//            case 1 =>
//                // 正在拉动，未松手
//                if (!isTop) {
//                    // 没有到顶部
//                    model.downY = event.touches[0].y // 刷新当前按下的y轴坐标 - 触摸点相对于被触摸元素上边沿的Y坐标。
//                    Hilog.error(0x0000, "BezierCircle 2", "-----------------model.downY:${model.downY}")
//                } else {
//                    // 到顶部
//                    fristEnd = 0.0
//                    headerIsVisibleLoadMore = true // 头部布局是否显示 - true:显示布局，false：不显示布局
//                    footerIsVisibleLoadMore = false // 尾部布局是否显示 - true:显示布局，false：不显示布局
//                    model.footerHeight = 0.0
////                    let dragOffsetY = abs(event.touches[0].y - model.downY) // 到顶部之后开始手指移动偏移量
//                    let dragOffsetY = event.touches[0].y - a
//                    model.scroller.scrollEdge(Edge.Top)
//                    Hilog.warn(0x0000, "BezierCircle 2", "-----------------event.touches[0].y:${event.touches[0].y}, a:${a}")
//                    if (dragOffsetY > 0.0 && dragOffsetY <= model.initHeaderHeight) {
//                        // 实时刷新顶部布局高度
//                        model.headerHeight = dragOffsetY
//                    } else if (dragOffsetY > model.initHeaderHeight) {
//                        // 下拉超出初始范围
//                        model.headerHeight = model.initHeaderHeight
//                    }
//                    if (isHeader) {
//                        isHeader = false // 不可以绘制
//                        model.refreshHeaderCallback() // 调用回调方法
//                    }
//                }
//            case _ => return
//        }
//    }

    /**
     * 下拉释放
     */
//    func dragDownDirection_UP(): Unit {
//        if (model.refreshState == 1) {
//            if (model.headerHeight < model.initHeaderHeight) {
//                // 未下滑到指定位置则不刷新(头部高度小于默认高度)
//                refreshClose()
//            } else {
//                model.headerHeight = model.initHeaderHeight // 重置头部高度
//                model.scroller.scrollEdge(Edge.Top)
//                model.refreshState = 2 // 更改为刷新态
//                headerIsVisibleLoadMore = true // 头部布局是否显示 - true:显示布局，false：不显示布局
//                footerIsVisibleLoadMore = false // 尾部布局是否显示 - true:显示布局，false：不显示布局
//                // 头部布局开始刷新
//                model.topCallback(
//                    {
//                        =>
//                        // 刷新结束回调
//                        refreshClose()
//                    }
//                )
//            }
//        }
//    }

    /**
     * 上拉移动
     */
//    func dragUpDirection_Move(event: TouchEvent): Unit {
//        if(secondIsTop && !secondIsEnd){
//            // 到顶部没到底部
//            endDownY = secondY
//            let dragOffsetY = abs(secondY - topDownY)
//            if (dragOffsetY <= model.initHeaderHeight) {
//                model.headerHeight = dragOffsetY
//            }else {
//                model.headerHeight = model.initHeaderHeight + pow( dragOffsetY - model.initHeaderHeight, 0.8)
//            }
//            if (isHeader) {
//                isHeader = false // 不可以绘制
//                model.refreshHeaderCallback() // 调用回调方法
//            }
//            headerIsVisibleLoadMore = true
//            endDownY = secondY
//        }else if(!secondIsTop && secondIsEnd){
//            // 到底部没到顶部
//            let dragOffsetY = abs(secondY - endDownY)
//            if (dragOffsetY <= model.initFooterHeight) {
//                model.footerHeight = dragOffsetY
//            } else {
//                model.footerHeight = model.initFooterHeight + pow( dragOffsetY - model.initFooterHeight, 0.8)
//            }
//            if (isFooter) {
//                isFooter = false // 不可以绘制
//                model.refreshHeaderCallback() // 调用回调方法
//            }
//            footerIsVisibleLoadMore = true
//            topDownY = secondY
//        }else if(!secondIsTop && !secondIsEnd){
//            endDownY = secondY
//            topDownY = secondY
//        }else if(secondIsTop && secondIsEnd){
//            // 到顶部到底部
//        }
//        match (model.refreshState) {
//            case 0 =>
//                // 初始值
//                model.refreshState = 1
//            case 1 =>
//                if (isEnd) {
//                    Hilog.info(0x0000, "BezierCircle 2", "[isEnd]--------model.headerHeight = ${model.headerHeight}")
//                    model.headerHeight = 0.0
//                    headerIsVisibleLoadMore = false // 头部布局是否显示 - true:显示布局，false：不显示布局
//                    footerIsVisibleLoadMore = true // 尾部布局是否显示 - true:显示布局，false：不显示布局
//                    fristEnd = model.scroller.currentOffset().yOffset
//                    // 刷新坐标
//                    if (isFooter) {
//                        model.downY = event.touches[0].y // 刷新当前按下的y轴坐标 - 触摸点相对于被触摸元素上边沿的Y坐标。
//                    }
//                    // 到达底部临界值
//                    let dragOffsetY = abs(event.touches[0].y - model.downY) // 上拉高度
//                    if (dragOffsetY <= model.initFooterHeight) {
//                        // 实时刷新底部布局高度
//                        model.footerHeight = dragOffsetY
//                    } else if (dragOffsetY > model.initFooterHeight) {
//                        // 上拉超出初始范围
//                        model.footerHeight = model.initFooterHeight
//                    }
//                    if (isFooter) {
//                        isFooter = false // 不可以绘制
//                        model.refreshBottomCallback() // 调用回调方法
//                    }
//                } else {
//                    if (isFooter) {
//                        // 没有到达过底部
//                        model.downY = event.touches[0].y // 刷新当前按下的y轴坐标 - 触摸点相对于被触摸元素上边沿的Y坐标。
//                    } else if (fristEnd <= model.scroller.currentOffset().yOffset) {
//                        // 到达底部并且一直在底部
//                        let dragOffsetY = abs(event.touches[0].y - model.downY) // 下拉高度
//                        if (dragOffsetY <= model.initFooterHeight) {
//                            // 实时刷新底部布局高度
//                            model.footerHeight = dragOffsetY
//                        } else if (dragOffsetY > model.initFooterHeight) {
//                            // 上拉超出初始范围
//                            model.footerHeight = model.initFooterHeight
//                        }
//                    }else{
//                        // 到达底部不在底部
//                        model.downY = event.touches[0].y // 刷新当前按下的y轴坐标 - 触摸点相对于被触摸元素上边沿的Y坐标。
//                    }
//                }
//            case _ => return
//        }
//    }

    /**
     * 上拉释放
     */
//    func dragUpDirection_UP(): Unit {
//        Hilog.error(0x0000, "BezierCircle", "-----------------model.refreshState:${model.refreshState},model.footerHeight:${model.footerHeight}")
//        if (model.refreshState == 1) {
//            if (model.footerHeight < model.initFooterHeight) {
//                // 未下滑到指定位置则不刷新
//                refreshClose()
//            } else {
//                model.footerHeight = model.initFooterHeight // 重置尾部高度
//                model.scroller.scrollEdge(Edge.Bottom)
//                model.refreshState = 2 // 更改为刷新态
//                headerIsVisibleLoadMore = false // 头部布局是否显示 - true:显示布局，false：不显示布局
//                footerIsVisibleLoadMore = true // 尾部布局是否显示 - true:显示布局，false：不显示布局
//                // 尾部布局开始刷新
//                model.bottomCallback(
//                    {
//                        =>
//                        // 刷新结束回调
//                        refreshClose()
//                    }
//                )
//            }
//        }
//    }
}

@Observed
public class SmartRefreshSecondModel {
    var scroller: Scroller = Scroller() // 可滚动容器组件的控制器
    @Publish
    public var refreshState: Int64 = 0 // 刷新状态 | 0 NONE | 1 TOREFRESH | 2 REFRESHING | 3 REFRESHFINISH
    @Publish
    var expand: Bool = false // 是否显示标题,默认不显示
    @Publish
    var titleName: String = "" // 标题内容
    @Publish
    var titleHeight: Float64 = 50.0 // 标题高度。默认50vp
    @Publish
    var titleBackgroundColor: Color = Color.GRAY // 标题背景颜色。默认灰色
    @Publish
    var titleTextColor: Color = Color.WHITE // 标题文字颜色。默认白色
    @Publish
    var titleTextSize: Float64 = 16.0 // 标题文字大小。默认16
    @Publish
    var refreshPosition: Int64 = 2 // 判断是否需要下拉刷新和上拉加载，TOP = 0, BOTTOM = 1, TOPANDBOTTOM = 2
    @Publish
    var initRefreshing: Bool = true // 第一次进入页面是否下拉刷新，默认刷新
    @Publish
    var backgroundColor: Color = Color.GRAY // 刷新头部和尾部的背景色
    @Publish
    var backgroundShadowColor: Color = Color.WHITE // 刷新头部和尾部进度条颜色
    @Publish
    var fixedContent: Bool = false // 下拉头部布局是否跟随移动，默认跟随移动
    @Publish
    var initHeaderHeight: Float64 = 200.0 // 下拉头部布局默认高度
    @Publish
    var headerHeight: Float64 = 0.0 // 实际头部高度
    @Publish
    var initFooterHeight: Float64 = 200.0 // 上拉底部布局高度
    @Publish
    var footerHeight: Float64 = 0.0 // 实际底部高度





    @Publish
    var downY: Float64 = 0.0
    @Publish
    var currentMouseX: Float64 = 0.0 //获取下拉中鼠标的X轴坐标

    var scrollLocation: Int64 = 0 // HEAD = 0 MIDDER = 1 FOOT = 2,
    @Publish
    public var refreshDuration: Duration = 5000 * Duration.millisecond //刷新态持续时间
    @Publish
    var toRefreshDuration: Duration = 250 * Duration.millisecond //
    @Publish
    var refreshTimeOut: ?Timer = Option<Timer>.None
    @Publish
    var refreshInterval: Float64 = 0.0
    @Publish
    var latestYOffset: Float64 = 0.0
    @Publish
    var zHeaderIndex: Int32 = 2 //首部zIndex
    @Publish
    var zMainIndex: Int32 = 2
    @Publish
    var zFooterIndex: Int32 = 2

    var refreshCallback: () -> Unit = {
        =>
    } //刷新时的回调

    var refreshHeaderCallback: () -> Unit = {
        =>
    } //刷新时的回调
    @Publish
    var refreshHeaderCallbackState: Bool = true

    var refreshBottomCallback: () -> Unit = {
        =>
    } //刷新时的回调
    @Publish
    var refreshBottomCallbackState: Bool = false

    //waveSwipe
    @Publish
    var downYOffset: Float64 = 0.0
    @Publish
    var oldFixedContent: Bool = false
    @Publish
    var waterDropYTopCoordinate: Float64 = 0.0
    @Publish
    var waterDropYMiddleCoordinate: Float64 = 400.0
    @Publish
    var waterDropYBottomCoordinate: Float64 = 600.0
    //class
    @Publish
    public var headerRefreshId: ?Timer = Option<Timer>.None

    @Publish
    var firstArriveBottomEdgeOffsetY: Float64 = 0.0
    @Publish
    var dragArriveBottomEdgeState: Bool = true
    @Publish
    var dragDirection: Bool = true //true：下拉  false上拉
    @Publish
    var scrollToEdgeStatus: Bool = false //滚动事件是否结束
    @Publish
    var initScrollerYOffset: Float64 = 0.0
    @Publish
    var tempDownY: Float64 = -1.0
    @Publish
    var scrollerEndYOffset: Float64 = 0.0 //和scrollerEndState结合使用
    @Publish
    var scrollerEndState: Bool = false //和scrollerEndYOffset结合使用

    var topCallback: (() -> Unit) -> Unit = {
        callback: () -> Unit => ()
    } // 下拉刷新接口回调

    var bottomCallback: (() -> Unit) -> Unit = {
        callback: () -> Unit => ()
    } // 上拉加载接口回调

    /**
     * 设置是否显示标题
     *
     * @param expand 是否显示标题
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setExpand(expand: Bool) : SmartRefreshSecondModel{
        this.expand = expand
        return this
    }

    /**
     * 设置标题内容
     *
     * @param expand 标题内容
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setTitleName(titleName: String) : SmartRefreshSecondModel{
        this.titleName = titleName
        return this
    }

    /**
     * 设置标题高度，单位vp
     *
     * @param expand 标题高度
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setTitleHeight(titleHeight: Float64) : SmartRefreshSecondModel{
        this.titleHeight = titleHeight
        return this
    }

    /**
     * 设置标题背景颜色
     *
     * @param expand 标题背景颜色
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setTitleBackgroundColor(titleBackgroundColor: Color) : SmartRefreshSecondModel{
        this.titleBackgroundColor = titleBackgroundColor
        return this
    }

    /**
     * 设置标题文字颜色
     *
     * @param expand 标题文字颜色
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setTitleTextColor(titleTextColor: Color) : SmartRefreshSecondModel{
        this.titleTextColor = titleTextColor
        return this
    }

    /**
     * 设置标题文字大小
     *
     * @param expand 标题文字大小
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setTitleTextSize(titleTextSize: Float64) : SmartRefreshSecondModel{
        this.titleTextSize = titleTextSize
        return this
    }

    /**
     * 设置第一次进入页面是否刷新
     *
     * @param expand 第一次进入页面是否刷新
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setNoInit(initRefreshing: Bool): SmartRefreshSecondModel {
        this.initRefreshing = initRefreshing
        return this
    }

    /**
     * 设置刷新头部和尾部的背景色
     *
     * @param expand 刷新头部和尾部的背景色
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setBackgroundColor(color: Color): SmartRefreshSecondModel {
        this.backgroundColor = color
        return this
    }

    /**
     * 设置刷新头部和尾部进度条颜色
     *
     * @param expand 刷新头部和尾部进度条颜色
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setBackgroundShadowColor(backgroundShadowColor: Color): SmartRefreshSecondModel {
        this.backgroundShadowColor = backgroundShadowColor
        return this
    }

    /**
     * 设置下拉头部布局是否跟随移动
     *
     * @param expand 下拉头部布局是否跟随移动
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setFixedContent(fixedContent: Bool): SmartRefreshSecondModel {
        this.fixedContent = fixedContent
        return this
    }

    /**
     * 设置下拉头部布局高度
     *
     * @param expand 下拉头部布局高度
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setInitHeaderHeight(initHeaderHeight: Float64): SmartRefreshSecondModel {
        this.initHeaderHeight = initHeaderHeight
        return this
    }

    /**
     * 设置上拉底部布局高度
     *
     * @param expand 上拉底部布局高度
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setInitFooterHeight(initFooterHeight: Float64): SmartRefreshSecondModel {
        this.initFooterHeight = initFooterHeight
        return this
    }



    func setFooterHeight(footerHeight: Float64): SmartRefreshSecondModel {
        this.footerHeight = footerHeight
        return this
    }

    func setCurrentMouseX(currentMouseX: Float64): SmartRefreshSecondModel {
        this.currentMouseX = currentMouseX
        return this
    }

    func getCurrentMouseX(): Float64 {
        return this.currentMouseX
    }

    func getBackgroundShadowColor(): Color {
        return this.backgroundShadowColor
    }

    func getHeaderRefreshId(): ?Timer {
        return this.headerRefreshId
    }

    func setHeaderRefreshId(headerRefreshId: Timer): SmartRefreshSecondModel {
        this.headerRefreshId = headerRefreshId
        return this
    }

    func getRefreshPosition(): Int64 {
        return this.refreshPosition
    }

    func setRefreshPosition(refreshPosition: Int64): SmartRefreshSecondModel {
        this.refreshPosition = refreshPosition
        return this
    }

    func getFixedContent(): Bool {
        return this.fixedContent
    }

    func getOffset(): Float64 { //下拉偏移量，标准为1
        if (this.headerHeight > this.initHeaderHeight) {
            return this.headerHeight / this.initHeaderHeight
        } else {
            return (this.headerHeight - this.latestYOffset) / this.initHeaderHeight
        }
    }

    func setRefreshCallback(callback: () -> Unit): SmartRefreshSecondModel { //设置头部刷新时的回调
        this.refreshHeaderCallback = callback
        return this
    }

    func setRefreshHeaderCallback(callback: () -> Unit): SmartRefreshSecondModel { //设置头部刷新时的回调
        this.refreshHeaderCallback = callback
        return this
    }

    func setRefreshBottomCallback(callback: () -> Unit): SmartRefreshSecondModel { //设置尾部刷新时的回调
        this.refreshBottomCallback = callback
        return this
    }

    public func getBackgroundColor(): Color {
        return this.backgroundColor
    }

    func setToRefreshDuration(toRefreshDuration: Duration): SmartRefreshSecondModel {
        this.toRefreshDuration = toRefreshDuration
        return this
    }

    func getToRefreshDuration(): Duration {
        return this.toRefreshDuration
    }

    public func setRefreshDuration(duration: Duration): SmartRefreshSecondModel {
        if (duration <= (0 * Duration.millisecond)) {
            this.refreshDuration = 1 * Duration.millisecond
        } else {
            this.refreshDuration = duration
        }
        return this
    }

    public func getRefreshDuration(): Duration {
        return refreshDuration
    }

    func getInitFooterHeight(): Float64 {
        return this.initFooterHeight
    }

    func getInitHeaderHeight(): Float64 {
        return this.initHeaderHeight
    }

    func setHeaderHeight(headerHeight: Float64): SmartRefreshSecondModel {
        this.headerHeight = headerHeight
        return this
    }

    func getHeaderHeight(): Float64 {
        return this.headerHeight
    }

    /**
     * 设置下拉刷新接口回调
     *
     * @param topCallback 下拉刷新接口回调
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setTopCallback(topCallback: (() -> Unit) -> Unit) : SmartRefreshSecondModel{
        this.topCallback = topCallback
        return this
    }

    /**
     * 设置上拉加载接口回调
     *
     * @param topCallback 上拉加载接口回调
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setBottomCallback(bottomCallback: (() -> Unit) -> Unit) : SmartRefreshSecondModel{
        this.bottomCallback = bottomCallback
        return this
    }
}
