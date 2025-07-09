/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.game

import ohos.state_macro_manage.*
import std.random.*
import ohos.resource_manager.__GenerateResource__

@Component
public class AirplaneGameBody {
    @Link
    var model: SmartRefreshForGameModel // model数据
    @State
    var enemyPlainList: ObservedArrayList<BulletModel> = ObservedArrayList<BulletModel>() // 敌方坦克对象列表
    @State
    var bulletList: ObservedArrayList<BulletModel> = ObservedArrayList<BulletModel>() // 子弹对象列表
    var flySpeed: Float64 = 3.0 // 坦克每次移动步数
    var bulletSpeed: Float64 = 8.0 //子弹每次移动步数
    var screenWidth: Float64 = px2vp(Int64(getDefaultDisplaySync().width).px).getOrThrow().value // 屏幕宽度 - 单位vp
    var pullRefreshImage1: AppResource = @r(app.media.plan_diren_b) // 图片1 - 敌人坦克
    var pullRefreshImage2: AppResource = @r(app.media.zidan_b) // 图片1 - 子弹
    var pullRefreshImage3: AppResource = @r(app.media.plan_me_b) // 图片1 - 自己坦克
    var pullRefreshImage4: AppResource = @r(app.media.plan_diren) // 图片2 - 敌人坦克
    var pullRefreshImage5: AppResource = @r(app.media.zidan) // 图片2 - 子弹
    var pullRefreshImage6: AppResource = @r(app.media.plan_me) // 图片2 - 自己坦克
    var startGameBool: Bool = true // 游戏结束标志
    var tankIndex: Int64 = 0 // 敌人坦克循环自增数量
    var bulletIndex: Int64 = 0 // 子弹循环自增数量
    var translateY: Float64 = 0.0 // 自己坦克偏移Y轴高度
    var timer: ?Timer = Option<Timer>.None // 定时器 - 开子线程使用

    protected override func aboutToAppear():Unit {
        model.gameText = model.textLoading
        enemyPlainList.clear()
        bulletList.clear()
        model.gameState = GameStateEnum.START
        startGameBool = true
        // 子线程创建敌人坦克、创建子弹、子弹走步数、敌人坦克走步数
        timer = Timer.once(
            Duration.Zero,
            {
                => while (startGameBool) {
                    for (i in 0..1) {
                        for (i in 0..25) {
                            sleep(20 * Duration.millisecond) // 延迟坦克和子弹走步数
                            if (startGameBool) {
                                // 游戏未结束 - 子弹和坦克走步数
                                drawStepTankAndBullet()
                            } else {
                                // 游戏结束
                                launch {
                                    startGameBool = false
                                    timer?.cancel()
                                    timer = Option<Timer>.None
                                    model.gameText = model.textGameOver
                                    enemyPlainList.clear()
                                    bulletList.clear()
                                    onFinishGame()
                                }
                                return
                            }
                        }
                        if (startGameBool) {
                            // 游戏未结束 - 创建子弹
                            bulletIndex++
                            drawBullet(bulletIndex)
                        } else {
                            // 游戏结束
                            launch {
                                startGameBool = false
                                timer?.cancel()
                                timer = Option<Timer>.None
                                model.gameText = model.textGameOver
                                enemyPlainList.clear()
                                bulletList.clear()
                                onFinishGame()
                            }
                            return
                        }
                    }
                    if (startGameBool) {
                        // 游戏未结束 - 创建坦克
                        tankIndex++
                        drawTank(tankIndex)
                    } else {
                        // 游戏结束
                        launch {
                            startGameBool = false
                            timer?.cancel()
                            timer = Option<Timer>.None
                            model.gameText = model.textGameOver
                            enemyPlainList.clear()
                            bulletList.clear()
                            onFinishGame()
                        }
                        return
                    }
                }
            }
        )
    }

    protected override func aboutToDisappear() :Unit{
        startGameBool = false
        timer?.cancel()
        timer = Option<Timer>.None
        model.gameText = model.textGameOver
        enemyPlainList.clear()
        bulletList.clear()
        onFinishGame()
    }

    func build() {
        Flex(FlexParams(direction: FlexDirection.Column, alignItems: ItemAlign.Start, justifyContent: FlexAlign.Start)) {
            Stack(Alignment.TopStart) {
                ForEach(
                    this.enemyPlainList,
                    itemGeneratorFunc: {
                        item: BulletModel, idx: Int64 => Image(enemyTank())
                            .width(model.enemyPlainSize)
                            .height(model.enemyPlainSize)
                            .offset(x: item.x, y: item.y)
//                            .translate(x: item.x, y: item.y)
                    },
                    keyGeneratorFunc: {
                        item: BulletModel, idx: Int64 => item.index.toString()
                    }
                )
                ForEach(
                    this.bulletList,
                    itemGeneratorFunc: {
                        item: BulletModel, idx: Int64 => Image(bullet())
                            .width(model.bulletSize)
                            .height(model.bulletSize)
                            .offset(x: item.x, y: item.y)
//                            .translate(x: item.x, y: item.y)
                    },
                    keyGeneratorFunc: {
                        item: BulletModel, idx: Int64 => item.index.toString()
                    }
                )
                Image(myOwnTank())
                    .width(model.myPlainSize)
                    .height(model.myPlainSize)
                    .objectFit(ImageFit.Fill)
                    .translate(x: (screenWidth - model.myPlainSize), y: model.myPlainY)
                Text(model.gameText)
                    .width(100.percent)
                    .height(100.percent)
                    .textAlign(TextAlign.Center)
                    .fontSize(30)
                    .fontColor(fontColor())
            }
            .width(100.percent)
            .height(100.percent)
            .backgroundColor(model.backgroundColor)
        }
        .width(100.percent)
        .height(100.percent)
    }

    /**
     * 文本颜色 - 和背景色相反
     */
    func fontColor(): Color {
        if (model.backgroundColor.toUInt32() == Color.WHITE.toUInt32()) {
            return Color.BLACK
        } else {
            return Color.WHITE
        }
    }

    /**
     * 敌人坦克 - 和背景色相反
     */
    func enemyTank(): AppResource {
        if (model.backgroundColor.toUInt32() == Color.WHITE.toUInt32()) {
            return pullRefreshImage1
        } else {
            return pullRefreshImage4
        }
    }

    /**
     * 子弹 - 和背景色相反
     */
    func bullet(): AppResource {
        if (model.backgroundColor.toUInt32() == Color.WHITE.toUInt32()) {
            return pullRefreshImage2
        } else {
            return pullRefreshImage5
        }
    }

    /**
     * 自己坦克 - 和背景色相反
     */
    func myOwnTank(): AppResource {
        if (model.backgroundColor.toUInt32() == Color.WHITE.toUInt32()) {
            return pullRefreshImage3
        } else {
            return pullRefreshImage6
        }
    }

    /**
     * 绘制敌人坦克
     */
    func drawTank(index: Int64) {
        launch {
            let m: Random = Random()
            let height = m.nextFloat64() * (model.initHeaderHeight - model.enemyPlainSize)
            let temp: BulletModel = BulletModel(index: index, x: (0.0 - model.enemyPlainSize), y: height) // 创建坦克
            enemyPlainList.append(temp) // 添加坦克
        }
    }

    /**
     * 绘制子弹
     */
    func drawBullet(index: Int64) {
        launch {
            let temp: BulletModel = BulletModel(index: index, x: (screenWidth - model.myPlainSize),
                y: model.myPlainY + (model.myPlainSize / 2.0) - (model.bulletSize / 2.0)) // 创建子弹
            bulletList.append(temp) // 添加子弹
        }
    }

    /**
     * 坦克和子弹走步数
     */
    func drawStepTankAndBullet() {
        launch {
            // 所有的坦克走步数
            for (i in 0..enemyPlainList.size) {
                enemyPlainList[i].x = enemyPlainList[i].x + flySpeed
            }
            // 所有的子弹走步数
            for (i in 0..bulletList.size) {
                bulletList[i].x = bulletList[i].x - bulletSpeed
            }
            let removeTank: ArrayList<Int64> = ArrayList<Int64>() // 要删除的坦克列表
            let removeBullet: ArrayList<Int64> = ArrayList<Int64>() // 要删除的子弹列表
            for (i in 0..enemyPlainList.size) {
                for (j in 0..bulletList.size) {
                    var bulletX: Float64 = bulletList[j].x // 子弹x轴位置 - 左边界
                    var bulletX2: Float64 = bulletList[j].x + model.bulletSize // 子弹x轴位置 - 右边界
                    var bulletY: Float64 = bulletList[j].y // 子弹y轴位置 - 上边界
                    var bulletY2: Float64 = bulletList[j].y + model.bulletSize // 子弹y轴位置 - 下边界
                    var enemyX: Float64 = enemyPlainList[i].x // 坦克x轴位置 - 左边界
                    var enemyX2: Float64 = enemyPlainList[i].x + model.enemyPlainSize // 坦克x轴位置 - 右边界
                    var enemyY: Float64 = enemyPlainList[i].y // 坦克y轴位置 - 上边界
                    var enemyY2: Float64 = enemyPlainList[i].y + model.enemyPlainSize // 坦克y轴位置 - 下边界
                    var myPlainX: Float64 = screenWidth - model.myPlainSize // 自己坦克x轴位置 - 左边界
                    var myPlainX2: Float64 = screenWidth // 自己坦克x轴位置 - 右边界
                    var myPlainY: Float64 = model.myPlainY // 自己坦克y轴位置 - 上边界
                    var myPlainY2: Float64 = model.myPlainY + model.myPlainSize // 自己坦克y轴位置 - 下边界
                    if (enemyPlainList[i].x > screenWidth) {
                        removeTank.add(enemyPlainList[i].index)
                    }
                    if (bulletList[j].x < -model.bulletSize) {
                        removeBullet.add(bulletList[j].index)
                    }
                    // 敌人坦克和子弹相撞
                    if ((bulletY >= enemyY && bulletY2 <= enemyY2) || (bulletY <= enemyY2 && bulletY2 >= enemyY2) || (bulletY <=
                        enemyY && bulletY2 >= enemyY)) {
                        // 子弹完全在坦克高度内 - 子弹上边界小于等于坦克上边界，子弹下边界小于等于坦克下边界 - bulletY >= enemyY && bulletY2 <= enemyY2
                        // 子弹部分在坦克高度内 - 在坦克上方重叠,子弹上边界小于等于坦克下边界，子弹下边界大于等于坦克下边界 - bulletY <= enemyY2 && bulletY2 >= enemyY2
                        // 子弹部分在坦克高度内 - 在坦克下方重叠,子弹上边界小于等于坦克上边界，子弹下边界大于等于坦克上边界 - bulletY <= enemyY && bulletY2 >= enemyY
                        if (bulletX <= enemyX2) {
                            // 子弹左边界和坦克右边界相交
                            removeTank.add(enemyPlainList[i].index)
                            removeBullet.add(bulletList[j].index)
                        }
                    }
                    // 敌人坦克和自己坦克相撞
                    if ((enemyY >= myPlainY && enemyY2 <= myPlainY2) || (enemyY <= myPlainY2 && enemyY2 >= myPlainY2) ||
                        (enemyY <= myPlainY && enemyY2 >= myPlainY)) {
                        if (myPlainX <= enemyX2) {
                            // 自己坦克左边界和坦克右边界相交
                            model.gameState = GameStateEnum.END
                            model.gameText = model.textGameOver
                            startGameBool = false
                            enemyPlainList.clear()
                            bulletList.clear()
                            onFinishGame()
                            return
                        }
                    }
                }
            }
            enemyPlainList.removeIf({
                tank =>
                // 删除敌人坦克
                for (i in 0..removeTank.size) {
                    if(removeTank[i] == tank.index){
                        return true
                    }
                }
                return false
            })
            bulletList.removeIf({
                tank =>
                // 删除子弹
                for (i in 0..removeBullet.size) {
                    if(removeBullet[i] == tank.index){
                        return true
                    }
                }
                return false
            })
//            // 删除子弹
//            for (i in 0..removeBullet.size) {
//                bulletList.remove(removeBullet[i])
//            }
        }
    }

    /**
     * 刷新结束并且游戏结束，重置数据状态
     */
    func onFinishGame() {
        if (model.refreshState == RefreshStateEnum.REFRESH_FINISH) {
            match (model.touchType) {
                case TouchType.Down | TouchType.Move => ()
                case _ => refreshHeightClose()
            }
        }
    }

    /**
     * 刷新结束并且游戏结束，并且手指无触摸，重置数据状态
     */
    func refreshHeightClose() {
        model.refreshState = RefreshStateEnum.NONE_REFRESH // 刷新状态更新 - 重置初始状态
        model.gameState = GameStateEnum.NONE // 刷新状态更新 - 重置初始状态
        model.headerHeight = 0.0 // 头部实际高度置为0
        model.gameText = model.textLoading // 重置游戏文本
    }
}

@Observed
public class BulletModel {
    @Publish
    var index: Int64 = 0 // 标识
    @Publish
    var x: Float64 = 0.0 // x轴偏移量
    @Publish
    var y: Float64 = 0.0 // y轴偏移量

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
