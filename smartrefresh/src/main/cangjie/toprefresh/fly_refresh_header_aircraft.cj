package smartrefresh.toprefresh

import ohos.state_macro_manage.*
import ohos.system_date_time.*
import std.sync.*
import std.time.*
import ohos.state_manage.*
import std.math.*
import smartrefresh.utils.*
import ohos.concurrency.launch

@Component
public class FlyRefreshHeaderAircraft {
    @Link
    var modelParam: SmartRefreshForFlyRefreshModel
    var mScale: Float64 = 0.0
    protected var mScaleX: Float64 = 1.0
    protected var mScaleY: Float64 = 1.0
    protected var mTrunk: Path2D = Path2D();
    protected var mBranch: Path2D = Path2D();
    var x: Int64 = 0
    var y: Int64 = 0
    @State
    var angle: Float32 = 0.0
    var isClick: Bool = true
    var isAdd: Bool = false
    var initHeight = 0.0
    @State
    var refresh: Bool = true
    var isRefreshState: Bool = false
    var index: Int64 = 0
    // 组件销毁后置为true，用于拦截已排队的launch任务，避免销毁后更新状态
    private var isDisposed: Bool = false

    protected override func aboutToAppear() {
        initHeight = modelParam.initHeaderHeight
        modelParam.setRefreshHeaderCallback({
            => startDraw()
        })
        if (modelParam.initRefreshing) {
            modelParam.refreshHeaderCallback()
            modelParam.initRefreshing = false
        }
        index++
    }

    protected override func aboutToDisappear(): Unit {
        isDisposed = true
        modelParam.headerRefreshId?.cancel()
        modelParam.headerRefreshId = Option<Timer>.None
    }

    func startDraw() {
        modelParam.headerRefreshId = Timer.repeat(
            Duration.Zero,
            50 * Duration.millisecond,
            {
                =>
                launch {
                    if (isDisposed) {
                        return
                    }
                    changeStatus()
                    refresh = !refresh
                }
            }
        )
    }

    func build() {
        Flex(FlexParams(direction: FlexDirection.Column, alignItems: ItemAlign.Center, justifyContent: FlexAlign.Start)) {
            Stack() {
                Circle().width(80).height(80).fill(Color(0x33AAFF))
                Path().animationStart(
                    AnimateParam(
                        duration: 1500,
                        curve: Curve.EaseOut,
                        delay: 200,
                        iterations: 1,
                        playMode: PlayMode.Normal
                    )
                ).commands('M4.02 42 L46 24 L4.02 6 L4 20 L36 24 L4 28z').fill(Color.WHITE).translate(x: x, y: y).
                    rotate(
                    z: 1.0,
                    centerX: 50.percent,
                    centerY: 50.percent,
                    angle: angle
                ).zIndex(999).animationEnd()
            }.onClick(
                {
                    event =>
                    angle = -30.0
                    modelParam.setHeaderHeight(340.0)
                    initHeight = 240.0
                    Timer.once(1000 * Duration.millisecond) {
                        launch {
                            if (isDisposed) {
                                return
                            }
                            modelParam.setHeaderHeight(200.0)
                            initHeight = 200.0
                            flyPosition()
                        }
                    }
                }
            ).position(x: 20.0, y: (initHeight - 40.0))
        }.width(100.percent).height(initHeight)
    }

    func changeStatus() {
        if (modelParam.refreshState == RefreshStateEnum.TO_REFRESH) { //下拉中
            angle = -30.0
            initHeight = modelParam.headerHeight
        } else if (modelParam.refreshState == RefreshStateEnum.REFRESHING) { //刷新中
            if (!isRefreshState) { //不在刷新中
                isRefreshState = true
                initHeight = modelParam.initHeaderHeight
                flyPosition()
            }
        } else { //停止刷新
            if (isAdd) {
                modelParam.refreshCallback()
                isAdd = false
            }
        }
    }

    func flyPosition() {
        if (isClick) {
            isClick = false
            x = 720
            y = -445
            angle = 0.0
            Timer.once(5200 * Duration.millisecond) {
                launch {
                    if (isDisposed) {
                        return
                    }
                    x = 0
                    y = 0
                    angle = 0.0
                    isRefreshState = false
                    isClick = true
                    isAdd = true
                }
            }
            Timer.once(3200 * Duration.millisecond) {
                launch {
                    if (isDisposed) {
                        return
                    }
                    x = -300
                    y = -10
                    angle = -180.0
                }
            }
            Timer.once(2200 * Duration.millisecond) {
                launch {
                    if (isDisposed) {
                        return
                    }
                    x = 1993
                    y = -100
                    angle = -180.0
                }
            }
        }
    }
}
