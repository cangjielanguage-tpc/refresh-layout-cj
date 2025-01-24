## 展示刷新和加载动画的自定义组件

### 介绍

一款OpenHarmony环境下可用的下拉刷新、上拉加载组件
支持设置内置动画的各种属性，支持设置自定义动画，支持lazyForEach的数据作为数据源。

### 1 组件主体

#### 1.1 BaseModel 组件控制器类

```cangjie
@Observed
public class BaseModel {
    /**
     * 设置是否在进入界面后自动触发一次刷新
     *
     * @param initRefreshing 是否在进入界面后自动触发一次刷新 true: 刷新 false: 不刷新
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setInitRefreshing(initRefreshing: Bool): BaseModel 

    /**
     * 设置下拉头部布局是否跟随移动
     *
     * @param fixedContent 下拉头部布局是否跟随移动
     * @return BaseModel 当前对象
     */
    public func setFixedContent(fixedContent: Bool): BaseModel 

    /**
     * 设置头部组件的默认高度，单位为px，拉动超出此高度时会触发下拉刷新
     *
     * @param initHeaderHeight 默认高度
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setInitHeaderHeight(initHeaderHeight: Float64): BaseModel 

    /**
     * 设置尾部组件的默认高度，单位为px
     *
     * @param initFooterHeight 默认高度
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setInitFooterHeight(initFooterHeight: Float64): BaseModel 

    /**
     * 选择下拉刷新和上拉加载模式
     *
     * @param refreshPosition 是否需要下拉刷新和上拉加载 TOP只有下拉刷新 BOTTOM只有上拉加载 TOP_AND_BOTTOM上拉和下拉都有
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setRefreshPosition(refreshPosition: RefreshPositionEnum): BaseModel 

    /**
     * 设置是否显示标题
     *
     * @param showTitle 是否显示标题
     * @return BaseModel 当前对象
     */
    public func setShowTitle(showTitle: Bool): BaseModel 

    /**
     * 设置标题内容
     *
     * @param titleName 标题内容
     * @return BaseModel 当前对象
     */
    public func setTitleName(titleName: String): BaseModel 

    /**
     * 设置标题高度，单位vp
     *
     * @param titleHeight 标题高度
     * @return BaseModel 当前对象
     */
    public func setTitleHeight(titleHeight: Float64): BaseModel }

    /**
     * 设置标题背景颜色
     *
     * @param titleBackgroundColor 标题背景颜色
     * @return BaseModel 当前对象
     */
    public func setTitleBackgroundColor(titleBackgroundColor: Color): BaseModel 

    /**
     * 设置标题文字颜色
     *
     * @param titleTextColor 标题文字颜色
     * @return BaseModel 当前对象
     */
    public func setTitleTextColor(titleTextColor: Color): BaseModel 

    /**
     * 设置标题文字大小
     *
     * @param titleTextSize 标题文字大小
     * @return BaseModel 当前对象
     */
    public func setTitleTextSize(titleTextSize: Float64): BaseModel 

    /**
     * 设置刷新头部和尾部的背景色
     *
     * @param color 刷新头部和尾部的背景色
     * @return BaseModel 当前对象
     */
    public func setBackgroundColor(color: Color): BaseModel 

    /**
     * 设置刷新头部和尾部进度条颜色
     *
     * @param shadowColor 刷新头部和尾部进度条颜色
     * @return BaseModel 当前对象
     */
    public func setBackgroundShadowColor(shadowColor: Color): BaseModel 

    /**
     * 用户设置数据获取方法，下拉刷新触发时会调用，数据获取完毕，调用回调方法通知头部组件结束
     *
     * @param headerDataCallback 下拉刷新接口回调
     * @return BaseModel 当前对象
     */
    public func setHeaderDataCallback(headerDataCallback: (() -> Unit) -> Unit): BaseModel 

    /**
     * 用户设置数据获取方法，上拉加载触发时会调用，数据获取完毕，调用回调方法通知头部组件结束
     *
     * @param footerDataCallback 上拉加载接口回调
     * @return BaseModel 当前对象
     */
    public func setFooterDataCallback(footerDataCallback: (() -> Unit) -> Unit): BaseModel 

    /**
     * 设置刷新完成后停留时间，用于完成结束动画
     *
     * @param refreshFinishStopDuration 刷新完成后停留时间
     *
     * @return BaseModel 当前ClassicsMainModel对象
     */
    public func setRefreshFinishStopDuration(refreshFinishStopDuration: Duration): BaseModel 

    // ------------ Classics专用 ---------------------------------------------------------------------------------------

    /**
     * 设置绘制圆环的颜色
     *
     * @param accentColor 绘制圆环的颜色
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setAccentColor(accentColor: Color): BaseModel 

    /**
     * 获取当前绘制圆环的颜色
     *
     * @return Color 绘制圆环的颜色
     */
    public func getAccentColor(): Color 

    /**
     * 设置文字颜色
     *
     * @param textColor 文字颜色
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setTextColor(textColor: Color): BaseModel 

    /**
     * 获取当前文字颜色
     *
     * @return Color 文字颜色
     */
    public func getTextColor(): Color 

    /**
     * 设置箭头的绘制长度
     *
     * @param drawableArrowSize 箭头的绘制长度
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setDrawableArrowSize(drawableArrowSize: Int32): BaseModel 

    /**
     * 获取当前箭头的绘制长度
     *
     * @return Int32 箭头的绘制长度
     */
    public func getDrawableArrowSize(): Int32 

    /**
     * 设置箭头长度默认值
     *
     * @param arrowInitSize 箭头长度默认值
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setArrowInitSize(arrowInitSize: Int32): BaseModel 

    /**
     * 设置是否绘制箭头
     *
     * @param canDrawArrow 是否绘制箭头 true: 绘制 false: 不绘制
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setCanDrawArrow(canDrawArrow: Bool): BaseModel 

    /**
     * 设置是否绘制圆环进度
     *
     * @param drawableProgress 是否绘制圆环进度 true: 绘制 false: 不绘制
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setDrawableProgress(drawableProgress: Bool): BaseModel 

    /**
     * 获取当前是否绘制圆环进度
     *
     * @return Bool 是否绘制圆环进度 true: 绘制 false: 不绘制
     */
    public func getDrawableProgress(): Bool 

    /**
     * 设置设置是否显示时间信息
     *
     * @param timeShowState 是否显示时间信息 true: 显示 false: 不显示
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setTimeShowState(timeShowState: Bool): BaseModel 

    /**
     * 获取当前设置是否显示时间信息
     *
     * @return Bool 是否显示时间信息 true: 显示 false: 不显示
     */
    public func getTimeShowState(): Bool 

    /**
     * 设置下拉过程中显示的信息
     *
     * @param refreshHeaderPullDown 下拉过程中显示的信息
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setRefreshHeaderPullDown(refreshHeaderPullDown: String): BaseModel 

    /**
     * 获取当前下拉过程中显示的信息
     *
     * @return String 下拉过程中显示的信息
     */
    public func getRefreshHeaderPullDown(): String 

    /**
     * 设置下拉到一定高度，可以触发刷新但未离手时显示的信息
     *
     * @param refreshHeaderRelease 可以触发刷新但未离手时显示的信息
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setRefreshHeaderRelease(refreshHeaderRelease: String): BaseModel 

    /**
     * 获取下拉到一定高度，可以触发刷新但未离手时显示的信息
     *
     * @return String 可以触发刷新但未离手时显示的信息
     */
    public func getRefreshHeaderRelease(): String 

    /**
     * 设置刷新中显示的信息
     *
     * @param refreshHeaderRefreshing 刷新中显示的信息
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setRefreshHeaderRefreshing(refreshHeaderRefreshing: String): BaseModel 

    /**
     * 获取当前刷新中显示的信息
     *
     * @return String 刷新中显示的信息
     */
    public func getRefreshHeaderRefreshing(): String 

    /**
     * 设置刷新完成显示的信息
     *
     * @param refreshHeaderRefreshFinish 刷新完成显示的信息
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setRefreshHeaderRefreshFinish(refreshHeaderRefreshFinish: String): BaseModel 

    /**
     * 获取当前刷新完成显示的信息
     *
     * @return String 刷新完成显示的信息
     */
    public func getRefreshHeaderRefreshFinish(): String 

    /**
     * 设置刷新失败显示的信息
     *
     * @param refreshHeaderFailed 刷新失败显示的信息
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setRefreshHeaderFailed(refreshHeaderFailed: String): BaseModel 

    /**
     * 获取当前刷新失败显示的信息
     *
     * @return String 刷新失败显示的信息
     */
    public func getRefreshHeaderFailed(): String 

    /**
     * 设置上拉时显示的信息
     *
     * @param refreshFooterPullDown 上拉时显示的信息
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setRefreshFooterPullDown(refreshFooterPullDown: String): BaseModel 

    /**
     * 获取当前上拉时显示的信息
     *
     * @return String 上拉时显示的信息
     */
    public func getRefreshFooterPullDown(): String 

    /**
     * 设置上拉超过一定高度可以触发刷新时显示的信息
     *
     * @param refreshFooterRelease 上拉超过一定高度可以触发刷新时显示的信息
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setRefreshFooterRelease(refreshFooterRelease: String): BaseModel 

    /**
     * 获取当前上拉超过一定高度可以触发刷新时显示的信息
     *
     * @return String 上拉超过一定高度可以触发刷新时显示的信息
     */
    public func getRefreshFooterRelease(): String 

    /**
     * 设置上拉刷新中显示的信息
     *
     * @param refreshFooterRefreshing 上拉刷新中显示的信息
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setRefreshFooterRefreshing(refreshFooterRefreshing: String): BaseModel 

    /**
     * 获取当前上拉刷新中显示的信息
     *
     * @return String 上拉刷新中显示的信息
     */
    public func getRefreshFooterRefreshing(): String 

    /**
     * 设置上拉刷新完成显示的信息
     *
     * @param refreshFooterRefreshFinish 上拉刷新完成显示的信息
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setRefreshFooterRefreshFinish(refreshFooterRefreshFinish: String): BaseModel 

    /**
     * 获取当前上拉刷新完成显示的信息
     *
     * @return String 上拉刷新完成显示的信息
     */
    public func getRefreshFooterRefreshFinish(): String 

    /**
     * 设置上拉刷新失败显示的信息
     *
     * @param refreshFooterFailed 上拉刷新失败显示的信息
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setFefreshFooterFailed(refreshFooterFailed: String): BaseModel 

    /**
     * 获取当前上拉刷新完成显示的信息
     *
     * @return String 上拉刷新完成显示的信息
     */
    public func getFefreshFooterFailed(): String 

    /**
     * 设置标题文字大小
     *
     * @param textSizeTitle 标题文字大小
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setTextSizeTitle(textSizeTitle: Length): BaseModel 

    /**
     * 获取标题文字大小
     *
     * @return Length 标题文字大小
     */
    public func getTextSizeTitle(): Length 

    /**
     * 设置时间信息文字大小
     *
     * @param textSizeTime 时间信息文字大小
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setTextSizeTime(textSizeTime: Length): BaseModel 

    /**
     * 获取时间信息文字大小
     *
     * @return Length 时间信息文字大小
     */
    public func getTextSizeTime(): Length 

    // ------------ Material专用 ---------------------------------------------------------------------------------------

    /**
     * 设置圆环的颜色数组，用于切换不同颜色
     *
     * @param resource 颜色数组
     *
     * @return BaseModel 当前对象
     */
    public func setProgressBackgroundColorArray(resource: Array<Color>): BaseModel 
}
```

#### 1.2 BaseLayout 自定义组件

```cangjie
// 创建组件控制器对象
@State var refreshModel: BaseModel = BaseModel()

@Builder
func testHeader() { /** 头部组件 **/ }

@Builder
func testMain() { /** 列表主体 **/ }

@Builder
func testFooter() { /** 尾部组件 **/ }

/**
 * BaseLayout 自定义组件
 *
 * @param model 组件控制器对象
 * @param header 头部组件 需使用@Builder修饰
 * @param mainContent 列表主体 需使用@Builder修饰
 * @param footer 尾部组件 需使用@Builder修饰
 */
BaseLayout(model: refreshModel, header: testHeader, mainContent: testMain, footer: testFooter)
```

#### 1.3 BezierCircle 组件控制器类

```cangjie
@Observed
public class SmartRefreshSecondModel {
    /**
     * 设置是否显示标题
     *
     * @param expand 是否显示标题
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setExpand(expand: Bool): SmartRefreshSecondModel 

    /**
     * 设置标题内容
     *
     * @param titleName 标题内容
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setTitleName(titleName: String): SmartRefreshSecondModel 

    /**
     * 设置标题高度，单位vp
     *
     * @param titleHeight 标题高度
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setTitleHeight(titleHeight: Float64): SmartRefreshSecondModel 

    /**
     * 设置标题背景颜色
     *
     * @param titleBackgroundColor 标题背景颜色
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setTitleBackgroundColor(titleBackgroundColor: Color): SmartRefreshSecondModel 

    /**
     * 设置标题文字颜色
     *
     * @param titleTextColor 标题文字颜色
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setTitleTextColor(titleTextColor: Color): SmartRefreshSecondModel 

    /**
     * 选择下拉刷新和上拉加载模式
     *
     * @param refreshPosition 是否需要下拉刷新和上拉加载 TOP只有下拉刷新 BOTTOM只有上拉加载 TOP_AND_BOTTOM上拉和下拉都有
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setRefreshPosition(refreshPosition: RefreshPositionEnum): SmartRefreshSecondModel 

    /**
     * 设置标题文字大小
     *
     * @param titleTextSize 标题文字大小
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setTitleTextSize(titleTextSize: Float64): SmartRefreshSecondModel 

    /**
     * 设置第一次进入页面是否刷新
     *
     * @param initRefreshing 第一次进入页面是否刷新
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setNoInit(initRefreshing: Bool): SmartRefreshSecondModel 

    /**
     * 设置刷新头部和尾部的背景色
     *
     * @param color 刷新头部和尾部的背景色
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setBackgroundColor(color: Color): SmartRefreshSecondModel 

    /**
     * 设置刷新头部和尾部进度条颜色
     *
     * @param backgroundShadowColor 刷新头部和尾部进度条颜色
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setBackgroundShadowColor(backgroundShadowColor: Color): SmartRefreshSecondModel 

    /**
     * 设置下拉头部布局是否跟随移动
     *
     * @param fixedContent 下拉头部布局是否跟随移动
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setFixedContent(fixedContent: Bool): SmartRefreshSecondModel 

    /**
     * 设置下拉头部布局高度
     *
     * @param initHeaderHeight 下拉头部布局高度
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setInitHeaderHeight(initHeaderHeight: Float64): SmartRefreshSecondModel 

    /**
     * 设置下拉刷新接口回调
     *
     * @param topCallback 下拉刷新接口回调
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setTopCallback(topCallback: (() -> Unit) -> Unit): SmartRefreshSecondModel 

    /**
     * 设置上拉底部布局高度
     *
     * @param initFooterHeight 上拉底部布局高度
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setInitFooterHeight(initFooterHeight: Float64): SmartRefreshSecondModel 

    /**
     * 设置上拉加载接口回调
     *
     * @param topCallback 上拉加载接口回调
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setBottomCallback(bottomCallback: (() -> Unit) -> Unit): SmartRefreshSecondModel 
}
```

#### 1.4 BezierCircle 自定义组件

```cangjie
// 创建组件控制器对象
@State var refreshModel: SmartRefreshSecondModel = SmartRefreshSecondModel()

@Builder
func testHeader() { /** 头部组件 **/ }

@Builder
func testMain() { /** 列表主体 **/ }

@Builder
func testFooter() { /** 尾部组件 **/ }

/**
 * SmartRefreshSecond 自定义组件
 *
 * @param model 组件控制器对象
 * @param header 头部组件 需使用@Builder修饰
 * @param mainContent 列表主体 需使用@Builder修饰
 * @param footer 尾部组件 需使用@Builder修饰
 */
SmartRefreshSecond(model: refreshModel, header: testHeader, mainContent: testMain, footer: testFooter)
```

#### 1.5 BezierRadar 组件控制器类

```cangjie
@Observed
public class BezierRadarModel {
    /**
     * 设置是否在进入界面后自动触发一次刷新
     *
     * @param initRefreshing 是否在进入界面后自动触发一次刷新 true: 刷新 false: 不刷新
     *
     * @return BezierRadarModel 当前BezierRadarModel对象
     */
    public func setInitRefreshing(initRefreshing: Bool): BezierRadarModel 

    /**
     * 设置下拉头部布局是否跟随移动
     *
     * @param fixedContent 下拉头部布局是否跟随移动
     * @return BezierRadarModel 当前对象
     */
    public func setFixedContent(fixedContent: Bool): BezierRadarModel 

    /**
     * 设置头部组件的默认高度，单位为px，拉动超出此高度时会触发下拉刷新
     *
     * @param initHeaderHeight 默认高度
     *
     * @return BezierRadarModel 当前BezierRadarModel对象
     */
    public func setInitHeaderHeight(initHeaderHeight: Float64): BezierRadarModel 

    /**
     * 选择下拉刷新和上拉加载模式
     *
     * @param refreshPosition 是否需要下拉刷新和上拉加载 TOP只有下拉刷新 BOTTOM只有上拉加载 TOP_AND_BOTTOM上拉和下拉都有
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setRefreshPosition(refreshPosition: RefreshPositionEnum): BezierRadarModel 

    /**
     * 设置是否显示标题
     *
     * @param showTitle 是否显示标题
     * @return BezierRadarModel 当前对象
     */
    public func setShowTitle(showTitle: Bool): BezierRadarModel 

    /**
     * 设置标题内容
     *
     * @param titleName 标题内容
     * @return BezierRadarModel 当前对象
     */
    public func setTitleName(titleName: String): BezierRadarModel 

    /**
     * 设置标题高度，单位vp
     *
     * @param titleHeight 标题高度
     * @return BezierRadarModel 当前对象
     */
    public func setTitleHeight(titleHeight: Float64): BezierRadarModel 

    /**
     * 设置标题背景颜色
     *
     * @param titleBackgroundColor 标题背景颜色
     * @return BezierRadarModel 当前对象
     */
    public func setTitleBackgroundColor(titleBackgroundColor: Color): BezierRadarModel 

    /**
     * 设置标题文字颜色
     *
     * @param titleTextColor 标题文字颜色
     * @return BezierRadarModel 当前对象
     */
    public func setTitleTextColor(titleTextColor: Color): BezierRadarModel 

    /**
     * 设置标题文字大小
     *
     * @param titleTextSize 标题文字大小
     * @return BezierRadarModel 当前对象
     */
    public func setTitleTextSize(titleTextSize: Float64): BezierRadarModel 

    /**
     * 设置刷新头部和尾部的背景色
     *
     * @param color 刷新头部和尾部的背景色
     * @return BezierRadarModel 当前对象
     */
    public func setBackgroundColor(color: Color): BezierRadarModel }

    /**
     * 设置刷新头部和尾部进度条颜色
     *
     * @param shadowColor 刷新头部和尾部进度条颜色
     * @return BezierRadarModel 当前对象
     */
    public func setBackgroundShadowColor(shadowColor: Color): BezierRadarModel 

    /**
     * 用户设置数据获取方法，下拉刷新触发时会调用，数据获取完毕，调用回调方法通知头部组件结束
     *
     * @param headerDataCallback 下拉刷新接口回调
     * @return BezierRadarModel 当前对象
     */
    public func setHeaderDataCallback(headerDataCallback: (() -> Unit) -> Unit): BezierRadarModel 

    /**
     * 设置刷新完成后停留时间，用于完成结束动画
     *
     * @param refreshFinishStopDuration 刷新完成后停留时间
     *
     * @return BezierRadarModel 当前ClassicsMainModel对象
     */
    public func setRefreshFinishStopDuration(refreshFinishStopDuration: Duration): BezierRadarModel 
}
```

#### 1.6 BezierRadar 自定义组件

```cangjie
// 创建组件控制器对象
@State var refreshModel: BezierRadarModel = BezierRadarModel()

@Builder
func testHeader() { /** 头部组件 **/ }

@Builder
func testMain() { /** 列表主体 **/ }

@Builder
func testFooter() { /** 尾部组件 **/ }

/**
 * SmartRefreshForBezierRadar 自定义组件
 *
 * @param model 组件控制器对象
 * @param header 头部组件 需使用@Builder修饰
 * @param mainContent 列表主体 需使用@Builder修饰
 * @param footer 尾部组件 需使用@Builder修饰
 */
BezierRadarLayout(model: refreshModel, header: testHeader, mainContent: testMain, footer: testFooter)
```

#### 1.7 Taurus自定义组件

```cangjie
// 创建组件控制器对象
@State var model: TaurusModel = TaurusModel()

@Builder
func header() { /** 头部组件 **/ }

@Builder
func mainContent() { /** 列表主体 **/ }

@Builder
func footer() { /** 尾部组件 **/ }

/**
 * TaurusLayout 自定义组件
 *
 * @param model 组件控制器对象
 * @param header 头部组件 需使用@Builder修饰
 * @param mainContent 列表主体 需使用@Builder修饰
 * @param footer 尾部组件 需使用@Builder修饰
 */
 TaurusLayout(
     model: model,
     header: testHeader,
     mainContent: testMain,
     footer: testFooter
 )
```

#### 1.8 TaurusModel组件控制器类

```cangjie
@Observed
public class TaurusModel {
    /**
     * 设置是否在进入界面后自动触发一次刷新
     *
     * @param initRefreshing 是否在进入界面后自动触发一次刷新 true: 刷新 false: 不刷新
     *
     * @return TaurusModel 当前TaurusModel对象
     */
    public func setInitRefreshing(initRefreshing: Bool): TaurusModel 

    /**
     * 设置头部组件的默认高度，单位为px，拉动超出此高度时会触发下拉刷新
     *
     * @param initHeaderHeight 默认高度
     *
     * @return TaurusModel 当前TaurusModel对象
     */
    public func setInitHeaderHeight(initHeaderHeight: Float64): TaurusModel 

    /**
     * 设置尾部组件的默认高度，单位为px
     *
     * @param initFooterHeight 默认高度
     *
     * @return TaurusModel 当前TaurusModel对象
     */
    public func setInitFooterHeight(initFooterHeight: Float64): TaurusModel 

    /**
     * 选择下拉刷新和上拉加载模式
     *
     * @param refreshPosition 是否需要下拉刷新和上拉加载 TOP只有下拉刷新 BOTTOM只有上拉加载 TOP_AND_BOTTOM上拉和下拉都有
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setRefreshPosition(refreshPosition: RefreshPositionEnum): TaurusModel 

    /**
     * 设置是否显示标题
     *
     * @param showTitle 是否显示标题
     * @return TaurusModel 当前对象
     */
    public func setShowTitle(showTitle: Bool): TaurusModel 

    /**
     * 设置标题内容
     *
     * @param titleName 标题内容
     * @return TaurusModel 当前对象
     */
    public func setTitleName(titleName: String): TaurusModel 

    /**
     * 设置标题高度，单位vp
     *
     * @param titleHeight 标题高度
     * @return TaurusModel 当前对象
     */
    public func setTitleHeight(titleHeight: Float64): TaurusModel 

    /**
     * 设置标题背景颜色
     *
     * @param titleBackgroundColor 标题背景颜色
     * @return TaurusModel 当前对象
     */
    public func setTitleBackgroundColor(titleBackgroundColor: Color): TaurusModel 

    /**
     * 设置标题文字颜色
     *
     * @param titleTextColor 标题文字颜色
     * @return TaurusModel 当前对象
     */
    public func setTitleTextColor(titleTextColor: Color): TaurusModel 

    /**
     * 设置标题文字大小
     *
     * @param titleTextSize 标题文字大小
     * @return TaurusModel 当前对象
     */
    public func setTitleTextSize(titleTextSize: Float64): TaurusModel 

    /**
     * 设置刷新头部和尾部的背景色
     *
     * @param color 刷新头部和尾部的背景色
     * @return TaurusModel 当前对象
     */
    public func setBackgroundColor(color: Color): TaurusModel 

    /**
     * 设置刷新头部和尾部进度条颜色
     *
     * @param shadowColor 刷新头部和尾部进度条颜色
     * @return TaurusModel 当前对象
     */
    public func setBackgroundShadowColor(shadowColor: Color): TaurusModel 

    /**
     * 用户设置数据获取方法，下拉刷新触发时会调用，数据获取完毕，调用回调方法通知头部组件结束
     *
     * @param headerDataCallback 下拉刷新接口回调
     * @return TaurusModel 当前对象
     */
    public func setHeaderDataCallback(headerDataCallback: (() -> Unit) -> Unit): TaurusModel 

    /**
     * 用户设置数据获取方法，上拉加载触发时会调用，数据获取完毕，调用回调方法通知头部组件结束
     *
     * @param footerDataCallback 上拉加载接口回调
     * @return TaurusModel 当前对象
     */
    public func setFooterDataCallback(footerDataCallback: (() -> Unit) -> Unit): TaurusModel }

    /**
     * 设置刷新完成后停留时间，用于完成结束动画
     *
     * @param refreshFinishStopDuration 刷新完成后停留时间
     *
     * @return TaurusModel 当前TaurusModel对象
     */
    public func setRefreshFinishStopDuration(refreshFinishStopDuration: Duration): TaurusModel 
}
```

#### 1.9 SmartRefreshForFlyRefresh自定义组件

```cangjie
// 创建组件控制器对象
@State var model: SmartRefreshForFlyRefreshModel = SmartRefreshForFlyRefreshModel()

@Builder
func header() { /** 头部组件 **/ }

@Builder
func mainContent() { /** 列表主体 **/ }

@Builder
func footer() { /** 尾部组件 **/ }

/**
 * SmartRefreshForFlyRefresh 自定义组件
 *
 * @param model 组件控制器对象
 * @param header 头部组件 需使用@Builder修饰
 * @param mainContent 列表主体 需使用@Builder修饰
 * @param footer 尾部组件 需使用@Builder修饰
 */
 SmartRefreshForFlyRefresh(
     modelFly: model,
     header: header,
     mainContent: mainContent,
     footer: footer
 )
```

#### 1.10 SmartRefreshForFlyRefreshModel组件控制器类

```cangjie
@Observed
public class SmartRefreshForFlyRefreshModel {
    /**
     * 设置第一次进入页面是否刷新
     *
     * @param initRefreshing 第一次进入页面是否刷新
     * @return SmartRefreshForFlyRefreshModel 当前对象
     */
    public func setNoInit(initRefreshing: Bool): SmartRefreshForFlyRefreshModel 

    /**
     * 设置刷新头部的背景色
     *
     * @param color 刷新头部的背景色
     * @return SmartRefreshForFlyRefreshModel 当前对象
     */
    public func setBackgroundColor(color: Color): SmartRefreshForFlyRefreshModel 

    /**
     * 设置刷新头部进度条颜色
     *
     * @param backgroundShadowColor 刷新头部进度条颜色
     * @return SmartRefreshForFlyRefreshModel 当前对象
     */
    public func setBackgroundShadowColor(backgroundShadowColor: Color): SmartRefreshForFlyRefreshModel 

    /**
     * 设置下拉头部布局标题栏默认高度
     *
     * @param initHeaderTitleHeight 下拉头部布局标题栏默认高度
     * @return SmartRefreshForFlyRefreshModel 当前对象
     */
    public func setInitHeaderTitleHeight(initHeaderTitleHeight: Float64): SmartRefreshForFlyRefreshModel 

    /**
     * 设置下拉头部布局高度
     *
     * @param initHeaderHeight 下拉头部布局高度
     * @return SmartRefreshForFlyRefreshModel 当前对象
     */
    public func setInitHeaderHeight(initHeaderHeight: Float64): SmartRefreshForFlyRefreshModel {

    /**
     * 设置实际头部刷新的高度
     *
     * @param initHeaderHeight 实际头部刷新的高度
     * @return SmartRefreshForFlyRefreshModel 当前对象
     */
    public func setHeaderHeight(headerHeight: Float64): SmartRefreshForFlyRefreshModel 
    
    /**
     * 设置下拉刷新接口回调
     *
     * @param topCallback 下拉刷新接口回调
     * @return SmartRefreshForFlyRefreshModel 当前对象
     */
    public func setTopCallback(topCallback: (() -> Unit) -> Unit): SmartRefreshForFlyRefreshModel 
}
```




### 2 头部下拉刷新组件

#### 2.1 Classics样式

```cangjie
// 创建组件控制器对象
@State var refreshModel: BaseModel = BaseModel()

// 创建头部组件 需使用@Builder修饰 方法名称可以自定义
@Builder
func testHeader() {
    /**
     * Classics样式头部组件
     *
     * @param model 组件控制器对象
     * @param pullRefreshImage 要显示的图片资源
     */
    ClassicsHeaderLayout(model: refreshModel, pullRefreshImage: @r(app.media.classicsRefreshing))
}
```

#### 2.2 Material样式

```cangjie
// 创建组件控制器对象
@State var refreshModel: BaseModel = BaseModel()

// 创建头部组件 需使用@Builder修饰 方法名称可以自定义
@Builder
func testHeader() {
    /**
     * Material样式头部组件
     *
     * @param model 组件控制器对象
     */
    MaterialHeaderLayout(model: refreshModel)
}
```

#### 2.3 WaterSwipe样式

```cangjie
// 创建组件控制器对象
@State var refreshModel: BaseModel = BaseModel()

// 创建头部组件 需使用@Builder修饰 方法名称可以自定义
@Builder
func testHeader() {
    /**
     * WaterSwipe样式头部组件
     *
     * @param smartModel 组件控制器对象
     */
    WaterSwipe(model: refreshModel)
}
```

#### 2.4 WaveSwipe样式

```cangjie
// 创建组件控制器对象
@State var refreshModel: BaseModel = BaseModel()

// 创建头部组件 需使用@Builder修饰 方法名称可以自定义
@Builder
func testHeader() {
    /**
     * WaveSwipe样式头部组件
     *
     * @param smartModel 组件控制器对象
     */
    WaveSwipe(model: refreshModel)
}
```

#### 2.5 BezierCircle样式

```cangjie
// 创建组件控制器对象
@State var model: SmartRefreshSecondModel = SmartRefreshSecondModel()

// 创建头部组件 需使用@Builder修饰 方法名称可以自定义
@Builder
func testHeader() {
	BezierCircle(model: model)
}
```

#### 2.6 BezierRadar样式

```cangjie
// 创建组件控制器对象
@State var refreshModel: BezierRadarModel = BezierRadarModel()

// 创建头部组件 需使用@Builder修饰 方法名称可以自定义
@Builder
func testHeader() {
    /**
     * BezierRadar样式头部组件
     *
     * @param smartModel 组件控制器对象
     */
    BezierRadarHeaderLayout(smartModel: refreshModel)
}
```

#### 2.7 Phoenix样式

```cangjie
// 创建组件控制器对象
@State var model: TaurusModel = TaurusModel()

// 创建头部组件 需使用@Builder修饰 方法名称可以自定义
@Builder
func testHeader() {
    PhoenixHeaderLayout(model: model, pullRefreshImage1: @r(app.media.xxx), pullRefreshImage2: @r(app.media.xxx),
        pullRefreshImage3: @r(app.media.xxx))
}
```

#### 2.8 Taurus样式

```cangjie
// 创建组件控制器对象
@State var model: TaurusModel = TaurusModel()

// 创建头部组件 需使用@Builder修饰 方法名称可以自定义
@Builder
func testHeader() {
    TaurusHeaderLayout(model: model)
}
```

#### 2.9 FlyRefreshStylePage样式

```cangjie
// 创建组件控制器对象
@State var model: SmartRefreshForFlyRefreshModel = SmartRefreshForFlyRefreshModel()

// 创建头部组件 需使用@Builder修饰 方法名称可以自定义
@Builder
func header() {
    FlyRefreshHeader(model: model, pullRefreshImage1: pullRefreshImage1, pullRefreshImage2: pullRefreshImage2,
        pullRefreshImage3: pullRefreshImage3, pullRefreshImage4: pullRefreshImage4,
        pullRefreshImage5: pullRefreshImage5, pullRefreshImage6: pullRefreshImage6,
        pullRefreshImage7: pullRefreshImage7, pullRefreshImage8: pullRefreshImage8)
}
```





### 3 底部上拉加载组件

#### 3.1 Classics样式

```cangjie
// 创建组件控制器对象
@State var model: BaseModel = BaseModel()

// 创建底部组件 需使用@Builder修饰 方法名称可以自定义
    @Builder
    func testFooter() {
        Column() {
            ClassicsFooterLayout(model: model)
        }.width(100.percent).padding(20.lpx)
    }
```

#### 3.2 Material样式

```cangjie
// 创建组件控制器对象
@State var model: BaseModel = BaseModel()

// 创建底部组件 需使用@Builder修饰 方法名称可以自定义
    @Builder
    func testFooter() {
        Column() {
            MaterialFooterLayout(model: model)
        }.width(100.percent).padding(20.lpx)
    }
```
#### 3.3 BezierCircle样式

```cangjie
// 创建组件控制器对象
@State var model: SmartRefreshSecondModel = SmartRefreshSecondModel()

// 创建底部组件 需使用@Builder修饰 方法名称可以自定义
    @Builder
    func testFooter() {
        Column() {
            BezierCircleBottom(model: model)
        }.width(100.percent).padding(20.lpx)
    }
```

#### 3.4 Phoenix样式

```cangjie
// 创建组件控制器对象
@State var model: TaurusModel = TaurusModel()

// 创建底部组件 需使用@Builder修饰 方法名称可以自定义
@Builder
func testFooter() {
    Column() {
        PhoenixFooterLayout(model: model, pullRefreshImage1: @r(app.media.xxx), pullRefreshImage2: @r(app.media.xxx),
        pullRefreshImage3: @r(app.media.xxx))
    }
}
```

#### 3.5 Taurus样式

```cangjie
// 创建组件控制器对象
@State var model: TaurusModel = TaurusModel()

// 创建底部组件 需使用@Builder修饰 方法名称可以自定义
@Builder
func testFooter() {
    Column() {
        TaurusFooterLayout(model: model)
    }
}
```