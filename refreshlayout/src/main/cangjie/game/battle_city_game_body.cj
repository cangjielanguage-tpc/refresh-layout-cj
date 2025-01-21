/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.game

import ohos.state_macro_manage.*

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
    var screenWidth: Float64 = px2vp(Int64(getDefaultDisplaySync().width).px).getOrThrow().value
    var bulletIndex: Int64 = 1
    var enemyIndex: Int64 = 0
    @Prop
    @Watch[onGameStateChange]
    var gameIsStart: Int8
    @Prop
    @Watch[onYStateChange]
    var downY: Float64
    var initBackgroundColor: Color
    var maxHeight: Float64 = px2vp(150.px).getOrThrow().value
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
    var accelerationTime: Float64 = 0.0
    var timeDraw: ?Timer = Option<Timer>.None
    var callBack: () -> Unit = {
        =>
    }

    func onFinishChange() {
        if (model.isNotifyFinish == 1) {
                if (model.isFinishSuccess) {
                    tipText = model.textLoadingFinish
                } else {
                    tipText = model.textLoadingFailed
                }
            }
    }

    func onGameStateChange() {
        if (gameIsStart == 1) {
            startGame()
        } else {
            stopGame()
        }
    }

    func onYStateChange() {
            if (model.downY < 0.0) {
                myPlainY = 0.0
            } else if (model.downY > (maxHeight - myPlainSize)) {
                myPlainY = (maxHeight - myPlainSize)
            } else {
                myPlainY = model.downY
            }
    }

    func startGame() {
            timeOutBullet = Option<Timer>.None
            timeOutPlain = Option<Timer>.None
            gameIsStart = 1
            isGameOver = false
            tipText = model.textLoading
    }

    func stopGame() {
            timeDraw?.cancel()
            timeDraw = Option<Timer>.None
            timeOutBullet?.cancel()
            timeOutBullet = Option<Timer>.None
            timeOutPlain?.cancel()
            timeOutPlain = Option<Timer>.None
            gameIsStart = 0
            isGameOver = false
            bulletList = ObservedArrayList<BulletModel>()
            enemyPlainList = ObservedArrayList<BulletModel>()
            tipText = model.textLoading
    }

    protected override func aboutToDisappear(): Unit {
        timeOutBullet?.cancel()
        timeOutBullet = Option<Timer>.None
        timeOutPlain?.cancel()
        timeOutPlain = Option<Timer>.None
        timeDraw?.cancel()
        timeDraw = Option<Timer>.None
    }

    func accelerationTimeFunction() {
        if (0 <= index && 200 >= index) {
            accelerationTime = 0.0
        } else if (200 < index && 400 >= index) {
            accelerationTime = 1.0
        } else if (400 < index && 600 >= index) {
            accelerationTime = 2.0
        } else if (600 < index && 800 >= index) {
            accelerationTime = 3.0
        } else if (800 < index && 1000 >= index) {
            accelerationTime = 4.0
        } else if (1000 < index && 1200 >= index) {
            accelerationTime = 5.0
        } else if (1200 < index && 1400 >= index) {
            accelerationTime = 6.0
        } else {
            accelerationTime = 7.0
        }
    }

    protected override func aboutToAppear() {
        tipText = model.textLoading
        if (initBackgroundColor.toUInt32() == Color.BLACK.toUInt32()) {
            initBackgroundColor = Color.WHITE
        }

        timeDraw = Timer.repeat(
            Duration.Zero,
            10 * Duration.millisecond,
            {
                => launch {
                    if (gameIsStart == 1) {
                        if (!isGameOver) {
                            accelerationTimeFunction()
                            index++
                        } else {
                            timeOutBullet?.cancel()
                            timeOutBullet = Option<Timer>.None
                            timeOutPlain?.cancel()
                            timeOutPlain = Option<Timer>.None
                            if (model.refreshState == 0) {
                                timeDraw?.cancel()
                                timeDraw = Option<Timer>.None
                            }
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
        var height = m.nextFloat64() * (180.0 - this.enemyPlainSize)
        return height
    }

    func drawEnemyPlain(enemyIndex: Int64) {
        if (timeOutPlain == Option<Timer>.None) {
            timeOutPlain = Timer.once(enemyShowTime) {
                =>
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
        var i: Int64 = 0
        for (enemyPlainListIndex in 0..(enemyPlainList.size)) {
            enemyPlainList[enemyPlainListIndex - i].x = enemyPlainList[enemyPlainListIndex - i].x + (flySpeed +
                accelerationTime)
            if (enemyPlainList[enemyPlainListIndex - i].x > screenWidth) {
                enemyPlainList.remove(enemyPlainListIndex - i)
                i++
            }
        }
    }

    func drawBullet(bulletIndex: Int64) {
        if (timeOutBullet == Option<Timer>.None) {
            timeOutBullet = Timer.once(bulletShowTime) {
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
        var i: Int64 = 0
        for (bulletListIndex in 0..(bulletList.size)) {
            bulletList[bulletListIndex - i].x = bulletList[bulletListIndex - i].x - (bulletSpeed + accelerationTime)
            if (bulletList[bulletListIndex - i].x < -50.0) {
                bulletList.remove(bulletListIndex - i)
                i++
            }
        }
    }

    func enemyPlainCollision() {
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

    func isDie() {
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
                this.tipText = this.model.textGameOver
                enemyPlainList = ObservedArrayList<BulletModel>()
                bulletList = ObservedArrayList<BulletModel>()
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
                        item: BulletModel, idx: Int64 => item.index.toString()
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
                        item: BulletModel, idx: Int64 => item.index.toString()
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
            }.width(100.percent).height(maxHeight).backgroundColor(initBackgroundColor)
        }.width(100.percent).height(maxHeight)
    }

    func calculationFontColor(): Color {
        if (this.initBackgroundColor.toUInt32() == Color.WHITE.toUInt32()) {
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
