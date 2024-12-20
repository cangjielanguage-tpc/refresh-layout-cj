/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package smartrefresh.toprefresh

import ohos.state_macro_manage.*
import std.math.*
import std.random.*
import std.time.*
import std.sync.*
import std.collection.*
import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.concurrency.launch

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
    var gameIsStart: Bool
    @Prop
    @Watch[onYStateChange]
    var downY: Float64
    var initBackgroundColor: Color
    var maxHeight: Float64 = px2vp(150.px).getOrThrow().value
    @Prop
    @Watch[onFinishChange]
    var isNotifyFinish: Bool
    @State
    var pullRefreshImage1: CJResource = @r(app.media.plan_diren_b)
    @State
    var pullRefreshImage2: CJResource = @r(app.media.zidan_b)
    @State
    var pullRefreshImage3: CJResource = @r(app.media.plan_me_b)
    var m: Random = Random()
    let mtx = ReentrantMutex()
    var list: ObservedArrayList<BulletModel> = ObservedArrayList<BulletModel>()

    func operationList(listIndex: Int8, operationIndex: Int8, bulletMdoel: BulletModel, index: Int64) {
        synchronized(mtx) {
            match (operationIndex) {
                case 1 => if (listIndex == 1) {
                    enemyPlainList.append(bulletMdoel)
                } else {
                    bulletList.append(bulletMdoel)
                }
                case 2 => if (listIndex == 1) {
                    enemyPlainList.remove(index)
                } else {
                    bulletList.remove(index)
                }
                case 3 => if (listIndex == 1) {
                    enemyPlainList[index].x = bulletMdoel.x
                    enemyPlainList[index].y = bulletMdoel.y
                    enemyPlainList[index].index = bulletMdoel.index
                } else {
                    bulletList[index].x = bulletMdoel.x
                    bulletList[index].y = bulletMdoel.y
                    bulletList[index].index = bulletMdoel.index
                }
                case 4 => if (listIndex == 1) {
                } else {
                }
                case 5 => if (listIndex == 1) {
                    enemyPlainList = ObservedArrayList<BulletModel>()
                } else {
                    bulletList = ObservedArrayList<BulletModel>()
                }
                case _ => list = list
            }
        }
    }

    func onFinishChange() {
        if (isNotifyFinish) {
            if (model.isFinishSuccess) {
                tipText = model.textLoadingFinish
            } else {
                tipText = model.textLoadingFailed
            }
        }
    }

    func onGameStateChange() {
        if (gameIsStart) {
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
        launch {
            timeOutBullet = Option<Timer>.None
            timeOutPlain = Option<Timer>.None
            gameIsStart = true
            isGameOver = false
            tipText = model.textLoading
        }
    }

    func stopGame() {
        launch {
            gameIsStart = false
            isGameOver = false
            operationList(1, 5, BulletModel(1, 0.0, 0.0), 0)
            operationList(2, 5, BulletModel(1, 0.0, 0.0), 0)
            tipText = model.textLoading
        }
    }

    protected open func aboutToAppear() {
        if (initBackgroundColor.toUInt32() == Color.BLACK.toUInt32()) {
            initBackgroundColor = Color.WHITE
        }
        Timer.repeat(
            Duration.Zero,
            10 * Duration.millisecond,
            {
                => if (gameIsStart) {
                    if (!isGameOver) {
                        launch {
                            index++
                        }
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
        )
        flySpeed = flySpeed
    }

    func onDraw(indexParam: Int64) {
        launch {
            if (!gameIsStart) {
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
                    var temp: BulletModel = BulletModel(
                        enemyIndex,
                        (0.0 - enemyPlainSize),
                        getEnemyInitHeight()
                    )
                    operationList(1, 1, temp, enemyIndex)
                    timeOutPlain?.cancel()
                    timeOutPlain = Option<Timer>.None
                }
            }
            var i: Int64 = 0
            for (index in 0..enemyPlainList.size) {
                var bulletModel: BulletModel = enemyPlainList[index - i]
                var temp: BulletModel = BulletModel(
                    bulletModel.index,
                    bulletModel.x + flySpeed,
                    bulletModel.y
                )
                operationList(1, 3, temp, index - i)
                if (bulletModel.x > screenWidth) {
                    operationList(1, 2, BulletModel(1, 0.0, 0.0), index - i)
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
                    var temp: BulletModel = BulletModel(
                        bulletIndex,
                        (screenWidth - myPlainSize),
                        myPlainY + (myPlainSize / 2.0) - (bulletSize / 2.0)
                    )
                    operationList(2, 1, temp, enemyIndex)
                    timeOutBullet?.cancel()
                    timeOutBullet = Option<Timer>.None
                }
            }
            var i: Int64 = 0
            for (index in 0..bulletList.size) {
                var bulletModel: BulletModel = bulletList[index - i]
                var temp: BulletModel = BulletModel(
                    bulletModel.index,
                    bulletModel.x - bulletSpeed,
                    bulletModel.y
                )
                operationList(2, 3, temp, index - i)
                if (bulletModel.x < -50.0) {
                    operationList(2, 2, BulletModel(1, 0.0, 0.0), index - i)
                    i++
                }
            }
        }
    }

    func enemyPlainCollision() {
        launch {
            var enemyPlainListRemove: Int64 = 0
            for (i in 0..enemyPlainList.size) {
                var bulletListRemove: Int64 = 0
                var enemyItem: BulletModel = enemyPlainList[i - enemyPlainListRemove]
                for (j in 0..bulletList.size) {
                    var bulletListItem: BulletModel = bulletList[j - bulletListRemove]
                    var bulletX: Float64 = bulletListItem.x
                    var bulletY: Float64 = bulletListItem.y + (bulletSize / 2.0)
                    var enemyX: Float64 = enemyItem.x
                    var enemyY: Float64 = enemyItem.y
                    if (((bulletX > enemyX) && (bulletX <= (enemyX + enemyPlainSize))) && ((bulletY > enemyY) && (bulletY <=
                        (enemyY + this.enemyPlainSize)))) {
                        operationList(1, 2, bulletListItem, i - enemyPlainListRemove)
                        enemyPlainListRemove++
                        operationList(2, 2, enemyItem, j - bulletListRemove)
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
                    this.tipText = this.model.textGameOver
                    operationList(1, 5, BulletModel(1, 0.0, 0.0), 0)
                    operationList(2, 5, BulletModel(1, 0.0, 0.0), 0)
                }
            }
        }
    }

    func build() {
        Flex(FlexParams(direction: FlexDirection.Column, alignItems: ItemAlign.Start, justifyContent: FlexAlign.Start)) {
            Text("${onDraw(index)}").visibility(Visibility.None)
            Stack(Alignment.TopStart) {
                ForEach(
                    enemyPlainList,
                    itemGeneratorFunc: {
                        item: BulletModel, idx: Int64 => Image(pullRefreshImage1).width(50).height(50).translate(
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
                    bulletList,
                    itemGeneratorFunc: {
                        item: BulletModel, idx: Int64 => Image(pullRefreshImage2).width(bulletSize).height(bulletSize).
                            translate(
                            x: item.x,
                            y: item.y,
                            z: Float64(index - index)
                        )
                    },
                    keyGeneratorFunc: {
                        item: BulletModel, idx: Int64 => item.index.toString()
                    }
                )

                Image(pullRefreshImage3).width(this.myPlainSize).height(this.myPlainSize).translate(
                    x: (screenWidth - myPlainSize),
                    y: myPlainY
                )

                Text(tipText).width(100.percent).height(100.percent).textAlign(TextAlign.Center).fontSize(30).fontColor(
                    calculationFontColor())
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
