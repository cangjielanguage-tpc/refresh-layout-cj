package smartrefresh.toprefresh

import ohos.state_macro_manage.*
import std.math.*
import std.random.*
import std.time.*
import std.sync.*
import std.collection.Stack as CollectionStack
import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.concurrency.launch
internal import ohos.resource_manager.*
internal import ohos.hilog.*
internal import ohos.base.*
internal import ohos.component.*
internal import ohos.state_manage.*
internal import ohos.display.*

@Component
public class AirplaneGameBody {
    @State
    var model: SmartRefreshForGameModel = SmartRefreshForGameModel()
    @State
    var index: Int64 = 0
    @State
    var enemyPlainList: ObservedArrayList<BulletModel> = ObservedArrayList<BulletModel>()
    @State
    var bulletList: ObservedArrayList<BulletModel> = ObservedArrayList<BulletModel>()
    @State
    var myPlainY: Float64 = 0.0
    @State
    var isGameOver: Bool = false
    @State
    var tipText: String = '玩个游戏解解闷'
    var flySpeed: Float64 = 3.0
    var bulletSpeed: Float64 = 8.0
    var enemyShowTime: Duration = 1000 * Duration.millisecond
    var bulletShowTime: Duration = 500 * Duration.millisecond
    var enemyPlainSize: Float64 = 50.0
    var myPlainSize: Float64 = 60.0
    var bulletSize: Float64 = 20.0
    var timeOutPlain: ?Timer = Option<Timer>.None
    var timeOutBullet: ?Timer = Option<Timer>.None
    // 组件销毁后置为true，用于拦截已排队的launch任务，避免销毁后更新状态
    private var isDisposed: Bool = false
    // 保存游戏循环的周期定时器，组件销毁时统一取消
    private var gameLoopTimer: ?Timer = Option<Timer>.None
    var screenWidth: Float64 = px2vp(Int64(getDefaultDisplaySync().width).px)
        .getOrThrow()
        .value
    var bulletIndex: Int64 = 1
    var enemyIndex: Int64 = 0
    @Prop
    @Watch[onGameStateChange]
    var gameIsStart: Int8
    @Prop
    @Watch[onYStateChange]
    var downY: Float64
    var initBackgroundColor: Color
    var maxHeight: Float64 = px2vp(150.px)
        .getOrThrow()
        .value
    @Prop
    @Watch[onFinishChange]
    var isNotifyFinish: Int8
    @State
    var pullRefreshImage1: AppResource = @r(app.media.plan_diren_b)
    @State
    var pullRefreshImage2: AppResource = @r(app.media.zidan_b)
    @State
    var pullRefreshImage3: AppResource = @r(app.media.plan_me_b)
    var m: Random = Random()
    let mtx = ReentrantMutex()

    func onFinishChange() {
        launch {
            if (model.isNotifyFinish == 1) {
                if (model.isFinishSuccess) {
                    tipText = model.textLoadingFinish
                } else {
                    tipText = model.textLoadingFailed
                }
            }
        }
    }

    func onGameStateChange() {
        launch {
            if (gameIsStart == 1) {
                startGame()
            } else {
                stopGame()
            }
        }
    }

    func onYStateChange() {
        launch {
            model.setBackgroundColor(Color.PINK)
            if (model.downY < 0.0) {
                myPlainY = 0.0
            } else if (model.downY > (maxHeight - myPlainSize)) {
                myPlainY = (maxHeight - myPlainSize)
            } else {
                myPlainY = model.downY
            }
        }
    }

    func startGame() {
        launch {
            timeOutBullet = Option<Timer>.None
            timeOutPlain = Option<Timer>.None
            gameIsStart = 1
            isGameOver = false
            tipText = model.textLoading
        }
    }

    func stopGame() {
        launch {
            gameIsStart = 0
            isGameOver = false
            bulletList = ObservedArrayList<BulletModel>()
            enemyPlainList = ObservedArrayList<BulletModel>()
            tipText = model.textLoading
        }
    }

    protected open func aboutToAppear() {
        tipText = model.textLoading
        if (initBackgroundColor.toUInt32() == Color
            .BLACK
            .toUInt32()) {
            initBackgroundColor = Color.WHITE
        }
        gameLoopTimer = Timer.repeat(
            Duration.Zero,
            10 * Duration.millisecond,
            {
                => launch {
                    if (isDisposed) {
                        return
                    }
                    if (gameIsStart == 1) {
                        if (!isGameOver) {
                            index++
                        } else {
                            timeOutBullet?.cancel()
                            timeOutBullet = Option<Timer>.None
                            timeOutPlain?.cancel()
                            timeOutPlain = Option<Timer>.None
                        }
                    } else {
                        timeOutBullet?.cancel()
                        timeOutBullet = Option<Timer>.None
                        timeOutPlain?.cancel()
                        timeOutPlain = Option<Timer>.None
                    }
                }
            }
        )
        index = index
    }

    protected override func aboutToDisappear(): Unit {
        isDisposed = true
        gameLoopTimer?.cancel()
        gameLoopTimer = Option<Timer>.None
        timeOutBullet?.cancel()
        timeOutBullet = Option<Timer>.None
        timeOutPlain?.cancel()
        timeOutPlain = Option<Timer>.None
    }

    func onDraw(indexParam: Int64) {
        launch {
            if (gameIsStart == 0) {
                return
            }
            drawEnemyPlain(indexParam)
            drawBullet(indexParam)
            enemyPlainCollision()
            isDie()
        }
    }

    func getEnemyInitHeight(): Float64 {
        var height = m.nextFloat64() * (130.0 - this.enemyPlainSize)
        return height
    }

    func drawEnemyPlain(enemyIndex: Int64) {
        launch {
            if (timeOutPlain == Option<Timer>.None) {
                timeOutPlain = Timer.once(enemyShowTime) {
                    =>
                    launch {
                        if (isDisposed) {
                            return
                        }
                        var temp: BulletModel = BulletModel(
                            enemyIndex,
                            (0.0 - enemyPlainSize),
                            getEnemyInitHeight()
                        )
                        enemyPlainList.append(temp)
                        timeOutPlain?.cancel()
                        timeOutPlain = Option<Timer>.None
                    }
                }
            }
            var i: Int64 = 0
            for (index in 0..(enemyPlainList.size)) {
                enemyPlainList[index - i].x = enemyPlainList[index - i].x + flySpeed
                if (enemyPlainList[index - i].x > screenWidth) {
                    enemyPlainList.remove(index - i)
                    i++
                }
            }
        }
        return ""
    }

    func drawBullet(bulletIndex: Int64) {
        launch {
            if (timeOutBullet == Option<Timer>.None) {
                timeOutBullet = Timer.once(bulletShowTime) {
                    launch {
                        if (isDisposed) {
                            return
                        }
                        var temp: BulletModel = BulletModel(
                            bulletIndex,
                            (screenWidth - myPlainSize),
                            myPlainY + (myPlainSize / 2.0) - (bulletSize / 2.0)
                        )
                        bulletList.append(temp)
                        timeOutBullet?.cancel()
                        timeOutBullet = Option<Timer>.None
                    }
                }
            }
            var i: Int64 = 0
            for (index in 0..(bulletList.size)) {
                bulletList[index - i].x = bulletList[index - i].x - bulletSpeed
                if (bulletList[index - i].x < -50.0) {
                    bulletList.remove(index - i)
                    i++
                }
            }
        }
    }

    func enemyPlainCollision() {
        launch {
            var enemyPlainListRemove: Int64 = 0
            for (i in 0..(enemyPlainList.size)) {
                var bulletListRemove: Int64 = 0
                var enemyItem: BulletModel = enemyPlainList[i - enemyPlainListRemove]
                for (j in 0..(bulletList.size)) {
                    var bulletListItem: BulletModel = bulletList[j - bulletListRemove]
                    var bulletX: Float64 = bulletListItem.x
                    var bulletY: Float64 = bulletListItem.y + (bulletSize / 2.0)
                    var enemyX: Float64 = enemyItem.x
                    var enemyY: Float64 = enemyItem.y

                    if (((bulletX > enemyX) && (bulletX <= (enemyX + enemyPlainSize))) && ((bulletY > enemyY) && (bulletY <=
                        (enemyY + this.enemyPlainSize)))) {
                        enemyPlainList.remove(i - enemyPlainListRemove)
                        enemyPlainListRemove++
                        bulletList.remove(j - bulletListRemove)
                        bulletListRemove++
                        break
                    }
                }
            }
        }
    }

    func isDie() {
        launch {
            var tempEnemyPlainList: ObservedArrayList<BulletModel> = enemyPlainList
            for (i in 0..(tempEnemyPlainList.size)) {
                if (tempEnemyPlainList.size == 0) {
                    return
                }
                var item: BulletModel = tempEnemyPlainList[i]
                var a1: Float64 = screenWidth - (myPlainSize / 2.0)
                var b1: Float64 = myPlainY + (myPlainSize / 2.0)
                var a2: Float64 = item.x + (enemyPlainSize / 2.0)
                var b2: Float64 = item.y + (enemyPlainSize / 2.0)

                var centerDistance = sqrt(pow((a1 - a2), 2) + pow((b1 - b2), 2))
                if (centerDistance <= (myPlainSize / 2.0 + enemyPlainSize / 5.0)) {
                    isGameOver = true
                    timeOutBullet?.cancel()
                    timeOutBullet = Option<Timer>.None
                    timeOutPlain?.cancel()
                    timeOutPlain = Option<Timer>.None
                    this.tipText = this
                        .model
                        .textGameOver
                    enemyPlainList = ObservedArrayList<BulletModel>()
                    bulletList = ObservedArrayList<BulletModel>()
                }
            }
        }
    }

    func build() {
        Flex(FlexParams(direction: FlexDirection.Column, alignItems: ItemAlign.Start, justifyContent: FlexAlign.Start)) {
            Text("${onDraw(index)}").visibility(Visibility.None)
            Stack(Alignment.TopStart) {
                ForEach(
                    this.enemyPlainList,
                    itemGeneratorFunc: {
                        item: BulletModel, idx: Int64 => Image(pullRefreshImage1)
                            .width(50)
                            .height(50)
                            .translate(
                                x: item.x,
                                y: item.y,
                                z: Float64(index - index)
                            )
                    },
                    keyGeneratorFunc: {
                        item: BulletModel, idx: Int64 => item
                            .index
                            .toString()
                    }
                )

                ForEach(
                    this.bulletList,
                    itemGeneratorFunc: {
                        item: BulletModel, idx: Int64 => Image(pullRefreshImage2)
                            .width(bulletSize)
                            .height(bulletSize)
                            .translate(
                                x: item.x,
                                y: item.y,
                                z: Float64(index - index)
                            )
                    },
                    keyGeneratorFunc: {
                        item: BulletModel, idx: Int64 => item
                            .index
                            .toString()
                    }
                )

                Image(pullRefreshImage3)
                    .width(this.myPlainSize)
                    .height(this.myPlainSize)
                    .translate(
                        x: (screenWidth - myPlainSize),
                        y: myPlainY
                    )

                Text(tipText)
                    .width(100.percent)
                    .height(100.percent)
                    .textAlign(TextAlign.Center)
                    .fontSize(30)
                    .fontColor(calculationFontColor())
            }
                .width(100.percent)
                .height(maxHeight)
                .backgroundColor(initBackgroundColor)
        }
            .width(100.percent)
            .height(maxHeight)
    }

    func calculationFontColor(): Color {
        if (this
            .initBackgroundColor
            .toUInt32() == Color
            .WHITE
            .toUInt32()) {
            return Color.BLACK
        } else {
            return Color.WHITE
        }
    }
}

public class BulletModel {
    public var index: Int64 = 0
    public var x: Float64 = 0.0
    public var y: Float64 = 0.0

    public init(index: Int64, x: Float64, y: Float64) {
        this.index = index
        this.x = x
        this.y = y
    }

    public func setIndex(index: Int64) {
        this.index = index
    }

    public func setX(x: Float64) {
        this.x = x
    }

    public func setY(y: Float64) {
        this.y = y
    }

    public func getIndex(): Int64 {
        return index
    }

    public func getX(): Float64 {
        return x
    }

    public func getY(): Float64 {
        return y
    }
}
