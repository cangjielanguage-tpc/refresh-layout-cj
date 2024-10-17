
## 展示刷新和加载动画的自定义组件

### 介绍
一款OpenHarmony环境下可用的下拉刷新组件
支持设置内置动画的各种属性，支持设置自定义动画，支持lazyForEach的数据作为数据源。

### 1 组件主体

#### 1.1 SmartRefreshModel 组件控制器类

```cangjie
@Observed
public class SmartRefreshModel {
    /**
     * 获取刷新完成后暂停的时间
     *
     * @return Duration 暂停的时间
     */
    public func getRefreshFinishStopDuration(): Duration
    
    /**
     * 获取是否绘制尾部箭头
     *
     * @return Bool 是否绘制尾部箭头 true表示绘制 false表示不绘制
     */
    public func getClassicsBottomDrawableArrow(): Bool
  
    /**
     * 获取内容不充满时是否可以加载更多
     *
     * @return Bool 内容不充满时是否可以加载更多 true表示可以 false表示不可以
     */
    public func getEnableLoadMoreWhenContentNotFull(): Bool

    /**
     * 设置刷新时是否可以修改内容
     *
     * @param disableContentWhenLoading 刷新时是否可以修改内容 true表示可以 false表示不可以
     *
     * @return SmartRefreshModel 当前实例对象
     */
    public func setDisableContentWhenRefresh(disableContentWhenRefresh: Bool): SmartRefreshModel

    /**
     * 获取刷新时是否可以修改内容
     *
     * @return Bool 刷新时是否可以修改内容 true表示可以 false表示不可以
     */
    public func getDisableContentWhenRefresh(): Bool

    /**
     * 设置加载时是否可以修改内容
     *
     * @param disableContentWhenLoading 加载时是否可以修改内容 true表示可以 false表示不可以
     *
     * @return SmartRefreshModel 当前实例对象
     */
    public func setDisableContentWhenLoading(disableContentWhenLoading: Bool): SmartRefreshModel

    /**
     * 获取加载时是否可以修改内容
     *
     * @return Bool 加载时是否可以修改内容 true表示可以 false表示不可以
     */
    public func getDisableContentWhenLoading(): Bool

    /**
     * 设置箭头绘制尺寸
     *
     * @param drawableArrowSize 箭头绘制尺寸
     *
     * @return SmartRefreshModel 当前实例对象
     */
    public func setDrawableArrowSize(drawableArrowSize: Int32): SmartRefreshModel

    /**
     * 设置是否绘制箭头标记
     *
     * @param drawableArrow 是否绘制箭头标记 true表示绘制 false表示不绘制
     *
     * @return SmartRefreshModel 当前实例对象
     */
    public func setDrawableArrow(drawableArrow: Bool): SmartRefreshModel

    /**
     * 获取绘制箭头标记
     *
     * @return Bool 是否绘制箭头标记 true表示绘制 false表示不绘制
     */
    public func getDrawableArrow(): Bool

    /**
     * 设置是否绘制进度条
     *
     * @param drawableProgress 是否绘制进度条 true表示绘制 false表示不绘制
     *
     * @return SmartRefreshModel 当前实例对象
     */
    public func setDrawableProgress(drawableProgress: Bool): SmartRefreshModel

    /**
     * 获取是否绘制进度条
     *
     * @return Bool 是否绘制进度条 true表示绘制 false表示不绘制
     */
    public func getDrawableProgress(): Bool

    /**
     * 设置绘制进度条的尺寸
     *
     * @param drawableProgressSize 进度条的尺寸
     *
     * @return SmartRefreshModel 当前实例对象
     */
    public func setDrawableProgressSize(drawableProgressSize: Int64): SmartRefreshModel

    /**
     * 设置右侧内边距
     *
     * @param drawableMarginRight 内边距
     *
     * @return SmartRefreshModel 当前实例对象
     */
    public func setDrawableMarginRight(drawableMarginRight: Float64): SmartRefreshModel

    /**
     * 获取绘制的右侧内边距
     *
     * @return Float64 内边距
     */
    public func getDrawableMarginRight(): Float64

    /**
     * 设置重点色
     *
     * @param accentColor 重点色
     *
     * @return SmartRefreshModel 当前实例对象
     */
    public func setAccentColor(accentColor: Color): SmartRefreshModel

    /**
     * 获取重点色
     *
     * @return Color 重点色
     */
    public func getAccentColor(): Color

    /**
     * 设置进度背景配色方案资源
     *
     * @param resource 颜色数组
     *
     * @return SmartRefreshModel 当前实例对象
     */
    public func setProgressBackgroundColorSchemeResource(resource: Array<Color>): SmartRefreshModel

    /**
     * 设置标题提示信息顶部内边距
     *
     * @param textTimeMarginTop 标题提示信息顶部内边距
     *
     * @return SmartRefreshModel 当前实例对象
     */
    public func setTextTimeMarginTop(textTimeMarginTop: Float64): SmartRefreshModel

    /**
     * 设置标题提示信息的文字大小
     *
     * @param textSizeTitle 标题提示信息的文字大小
     *
     * @return SmartRefreshModel 当前实例对象
     */
    public func setTextSizeTitle(textSizeTitle: Length): SmartRefreshModel

    /**
     * 设置时间提示信息的文字大小
     *
     * @param textSizeTime 时间提示信息的文字大小
     *
     * @return SmartRefreshModel 当前实例对象
     */
    public func setTextSizeTime(textSizeTime: Length): SmartRefreshModel

    /**
     * 设置下拉放手时提示信息
     *
     * @param refreshHeaderRelease 下拉放手时提示信息
     *
     * @return SmartRefreshModel 当前实例对象
     */
    public func setRefreshHeaderRelease(refreshHeaderRelease: String): SmartRefreshModel

    /**
     * 设置下拉时提示信息
     *
     * @param refreshHeaderPullDown 下拉时提示信息
     *
     * @return SmartRefreshModel 当前实例对象
     */
    public func setRefreshHeaderPullDown(refreshHeaderPullDown: String): SmartRefreshModel

    /**
     * 设置刷新中提示信息
     *
     * @param refreshHeaderRefreshing 刷新中提示信息
     *
     * @return SmartRefreshModel 当前实例对象
     */
    public func setRefreshHeaderRefreshing(refreshHeaderRefreshing: String): SmartRefreshModel

    /**
     * 设置刷新结束提示信息
     *
     * @param refreshHeaderRefreshFinish 刷新结束提示信息
     *
     * @return SmartRefreshModel 当前实例对象
     */
    public func setRefreshHeaderRefreshFinish(refreshHeaderRefreshFinish: String): SmartRefreshModel

    /**
     * 设置刷新失败错误信息
     *
     * @param refreshHeaderFailed 刷新失败错误信息
     *
     * @return SmartRefreshModel 当前实例对象
     */
    public func setRefreshHeaderFailed(refreshHeaderFailed: String): SmartRefreshModel

    /**
     * 设置是否可以下拉刷新
     *
     * @param enableRefresh 下拉刷新状态 true表示可以刷新 false表示不可以刷新
     *
     * @return SmartRefreshModel 当前实例对象
     */
    public func setEnableRefresh(enableRefresh: Bool): SmartRefreshModel

    /**
     * 获取是否可以下拉刷新
     *
     * @return Bool 下拉刷新状态 true表示可以刷新 false表示不可以刷新
     */
    public func getEnableRefresh(): Bool
    
    /**
     * 获取是否可以加载更多
     *
     * @return Bool 加载更多状态 true表示可以加载 false表示不可以加载
     */
    public func getEnableLoadMore(): Bool

    /**
     * 获取头部的起始偏移量
     *
     * @return Int32 起始偏移量
     */
    public func getSrlHeaderInsetStart(): Int32

    /**
     * 获取尾部的起始偏移量
     *
     * @return Int32 起始偏移量
     */
    public func getSrlFooterInsetStart(): Int32

    /**
     * 获取下拉的y方向的移动距离
     *
     * @return Float64 移动距离
     */
    public func getDownYOffset(): Float64

    /**
     * 获取下拉中触摸点的X轴坐标
     *
     * @return Float64 当前触摸点的x坐标值
     */
    public func getCurrentMouseX(): Float64

    /**
     * 设置背景阴影颜色
     *
     * @param backgroundShadowColor 背景阴影颜色
     *
     * @return SmartRefreshModel 当前实例对象
     */
    public func setBackgroundShadowColor(backgroundShadowColor: Color): SmartRefreshModel

    /**
     * 获取时间信息显示状态
     *
     * @return Bool true表示显示 false表示不显示
     */
    public func getTimeShowState(): Bool

    /**
     * 设置是否显示时间信息
     *
     * @param timeShowState 是否显示 true表示显示 false表示不显示
     *
     * @return SmartRefreshModel 当前实例对象
     */
    public func setTimeShowState(timeShowState: Bool): SmartRefreshModel

    /**
     * 获取是否固定内容
     *
     * @return Bool true表示是 false表示不是
     */
    public func getFixedContent(): Bool

    /**
     * 设置是否固定内容, 限制刷新时不能滑动列表
     *
     * @param fixedContent 是否是固定内容 true表示是 false表示不是
     *
     * @return SmartRefreshModel 当前实例对象
     */
    public func setFixedContent(fixedContent: Bool): SmartRefreshModel

    /**
     * 获取下拉偏移量，标准为1
     *
     * @return Float64 下拉偏移量
     */
    public func getOffset(): Float64

    /**
     * 获取上次刷新时间
     *
     * @return DateTime 上次刷新时间
     */
    public func getLastRefreshTime(): DateTime

    /**
     * 设置主题颜色
     *
     * @param color 要设置的颜色
     *
     * @return SmartRefreshModel 当前实例对象
     */
    public func setBackgroundColor(color: Color): SmartRefreshModel

    /**
     * 设置头部数据刷新时的回调
     *
     * @param callback 回调方法
     *
     * @return SmartRefreshModel 当前实例对象
     */
    public func setRefreshHeaderDataCallback(callback: () -> Unit): SmartRefreshModel

    /**
     * 设置头部刷新时的回调
     *
     * @param callback 回调方法
     *
     * @return SmartRefreshModel 当前实例对象
     */
    public func setRefreshHeaderCallback(callback: () -> Unit): SmartRefreshModel

    /**
     * 是否在进入界面时开启刷新
     *
     * @param initRefreshing 是否开启刷新 true表示开启 false表示关闭
     *
     * @return SmartRefreshModel 当前实例对象
     */
    public func setNoInit(initRefreshing: Bool): SmartRefreshModel

    /**
     * 获取刷新重置时间
     *
     * @return Duration 重置时间
     */
    public func getToRefreshDuration(): Duration

    /**
     * 设置刷新时长
     *
     * @param refreshDuration 刷新时长
     *
     * @return SmartRefreshModel 当前实例对象
     */
    public func setRefreshDuration(refreshDuration: Duration): SmartRefreshModel

    /**
     * 获取刷新时长
     *
     * @return Duration 刷新时长
     */
    public func getRefreshDuration(): Duration

    /**
     * 获取初始尾部高度
     *
     * @return Float64 初始尾部高度值
     */
    public func getInitFooterHeight(): Float64

    /**
     * 获取初始头部高度
     *
     * @return Float64 初始头部高度值
     */
    public func getInitHeaderHeight(): Float64

    /**
     * 设置头部高度
     *
     * @param headerHeight 头部高度
     *
     * @return SmartRefreshModel 当前实例对象
     */
    public func setHeaderHeight(headerHeight: Float64): SmartRefreshModel

    /**
     * 获取头部高度
     *
     * @return Float64 头部高度值
     */
    public func getHeaderHeight(): Float64
}
```

#### 1.2 SmartRefresh 自定义组件

```cangjie
// 创建组件控制器对象
@State var refreshModel: SmartRefreshModel = SmartRefreshModel()

@Builder
func testHeader() { /** 头部组件 **/ }

@Builder
func testMain() { /** 列表主体 **/ }

@Builder
func testFooter() { /** 尾部组件 **/ }

/**
 * SmartRefresh 自定义组件
 *
 * @param model 组件控制器对象
 * @param header 头部组件 需使用@Builder修饰
 * @param mainContent 列表主体 需使用@Builder修饰
 * @param footer 尾部组件 需使用@Builder修饰
 */
SmartRefresh(model: refreshModel, header: testHeader, mainContent: testMain, footer: testFooter)
```

#### 1.3 BezierRadar 组件控制器类

```cangjie
@Observed
public class SmartRefreshForBezierRadarModel {
    /**
     * 刷新开始时自动触发该方法，适合传入数据请求的方法
     *
     * @param callback 要触发的方法
     * @return SmartRefreshForBezierRadarModel 当前实例对象
     */
    public func setRefreshHeaderStartCallback(callback: () -> Unit): SmartRefreshForBezierRadarModel 
    
    /**
     * 结束头部刷新动画，一般在获取刷新数据完成之后调用
     */
    public func stopRefreshHeader(): Unit 
}
```

#### 1.4 BezierRadar 自定义组件

```cangjie
// 创建组件控制器对象
@State var refreshModel: SmartRefreshForBezierRadarModel = SmartRefreshForBezierRadarModel()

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
SmartRefreshForBezierRadar(model: refreshModel, header: testHeader, mainContent: testMain, footer: testFooter)
```

#### 1.5 SmartRefreshForGameModel 组件控制器类

```cangjie
@Observed
public class SmartRefreshForGameModel {
    /**
     * 设置游戏背景颜色
     *
     * @param Color 背景要修改的颜色
     * @return SmartRefreshForGameModel 当前实例对象
     */
    public func setBackgroundColor(color: Color): SmartRefreshForGameModel 
    
    /**
     * 设置游戏背景颜色
     * 
     * @return Color 返回当前背景的颜色
     */
    public func getBackgroundColor(): Color
}
```

#### 1.6 SmartRefreshForGame自定义组件

```cangjie
// 创建组件控制器对象
@State var refreshModel: SmartRefreshForGameModel = SmartRefreshForGameModel()

@Builder
func testHeader() { /** 头部组件 **/ }

@Builder
func testMain() { /** 列表主体 **/ }

@Builder
func testFooter() { /** 尾部组件 **/ }

/**
 * SmartRefreshForGame 自定义组件
 *
 * @param model 组件控制器对象
 * @param header 头部组件 需使用@Builder修饰
 * @param mainContent 列表主体 需使用@Builder修饰
 * @param footer 尾部组件 需使用@Builder修饰
 */
SmartRefreshForBezierRadar(model: refreshModel, header: testHeader, mainContent: testMain, footer: testFooter)
```


### 2 头部下拉刷新组件

#### 2.1 Classics样式
```cangjie
// 创建组件控制器对象
@State var refreshModel: SmartRefreshModel = SmartRefreshModel()

// 创建头部组件 需使用@Builder修饰 方法名称可以自定义
@Builder
func testHeader() {
    /**
     * Classics样式头部组件
     *
     * @param model 组件控制器对象
     * @param pullRefreshImage 要显示的图片资源
     */
    Classics(model: refreshModel, pullRefreshImage: @r(app.media.classicsRefreshing))
}
```

#### 2.2 Material样式
```cangjie
// 创建组件控制器对象
@State var refreshModel: SmartRefreshModel = SmartRefreshModel()

// 创建头部组件 需使用@Builder修饰 方法名称可以自定义
@Builder
func testHeader() {
    /**
     * Material样式头部组件
     *
     * @param model 组件控制器对象
     */
    Material(model: refreshModel)
}
```

#### 2.3 BezierRadar样式
```cangjie
// 创建组件控制器对象
@State var refreshModel: SmartRefreshForBezierRadarModel = SmartRefreshForBezierRadarModel()

// 创建头部组件 需使用@Builder修饰 方法名称可以自定义
@Builder
func testHeader() {
    /**
     * BezierRadar样式头部组件
     *
     * @param smartModel 组件控制器对象
     */
    BezierRadar(smartModel: refreshModel)
}
```

#### 2.4 WaterSwipe样式
```cangjie
// 创建组件控制器对象
@State var refreshModel: SmartRefreshModel = SmartRefreshModel()

// 创建头部组件 需使用@Builder修饰 方法名称可以自定义
@Builder
func testHeader() {
    /**
     * WaterSwipe样式头部组件
     *
     * @param refreshModel 组件控制器对象
     * @param pullRefreshImage 刷新用图片
     */
    WaterSwipe(model: smartModel, pullRefreshImage: @r(app.media.ic_loading))
}
```

#### 2.5 WaveSwipe样式
```cangjie
// 创建组件控制器对象
@State var refreshModel: SmartRefreshModel = SmartRefreshModel()

// 创建头部组件 需使用@Builder修饰 方法名称可以自定义
@Builder
func testHeader() {
    /**
     * WaveSwipe样式头部组件
     *
     * @param refreshModel 组件控制器对象
     */
    WaveSwipe(model: refreshModel)
}
```

#### 2.6 BattleCity样式
```cangjie
// 创建组件控制器对象
@State var refreshModel: SmartRefreshForGameModel = SmartRefreshForGameModel()

// 创建头部组件 需使用@Builder修饰 方法名称可以自定义
@Builder
func testHeader() {
	BattleCity(model: model, pullRefreshImage1: @r(app.media.plan_diren_b), pullRefreshImage2: @r(app.media.zidan_b), pullRefreshImage3: @r(app.media.plan_me_b))
}
```

### 3 底部上拉加载组件

#### 3.1 Classics样式
```cangjie

```