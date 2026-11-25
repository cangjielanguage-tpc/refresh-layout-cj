package smartrefresh.toprefresh

import ohos.state_macro_manage.*
import std.math.*
import std.random.*
import std.time.*
import std.sync.*
import std.collection.ArrayList
import std.collection.Stack as CollectionStack
import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos.concurrency.launch

@Component
public class HitBlockGameBody {
    @State
    var model: SmartRefreshForGameModel = SmartRefreshForGameModel()
    var blockHorizontalNum: Int64 = 3
    var blockVerticalNum: Int64 = 5
    var BLOCK_WIDTH_RATIO: Float64 = 0.01806
    var RACKET_POSITION_RATIO: Float64 = 0.8
    var BLOCK_POSITION_RATIO: Float64 = 0.08
    var DIVIDING_LINE_SIZE: Int64 = 1
    var DEFAULT_ANGLE: Int64 = 30

    var mCircle: Float64 = 7.0
    var blockLeft: Float64 = 0.0
    @State
    var cx: Float64 = 0.0
    @State
    var cy: Float64 = 0.0
    var pointList: ArrayList<TouchBlock> = ArrayList<TouchBlock>()
    var isLeft: Bool = true
    var angle: Float64 = 30.0
    var speed: Float64 = 3.0
    @State
    var rectList: ObservedArrayList<RectParam> = ObservedArrayList<RectParam>()
    var controllerSize: Float64 = 40.0
    var mOffsetY: Float64 = 55.0
    var isGameOver: Bool = false
    var offsetXY: Float64 = 1.0
    var blockBorderWidth: Float64 = 1.0
    var mScreenWidth: Float64 = px2vp(lpx2px(720.lpx).getOrThrow().value.px).getOrThrow().value
    var blockHeight: Float64 = 0.0
    var blockWidth: Float64 = 0.0
    @State
    var tipText: String = '玩个游戏解解闷'
    @State
    var slideOffset: Float64 = 0.0
    var mScreenHeight: Float64 = 0.0
    var initBackgroundColor: Color
    // 组件销毁后置为true，用于拦截已排队的launch任务，避免销毁后更新状态
    private var isDisposed: Bool = false
    // 保存游戏动画的周期定时器，组件销毁时统一取消
    private var gameTimer: ?Timer = Option<Timer>.None
    @Prop
    @Watch[onYStateChange]
    var downY: Float64
    @Prop
    @Watch[onFinishChange]
    var isNotifyFinish: Int8
    var mtx: ReentrantMutex = ReentrantMutex()

    func onYStateChange() {
        launch {
            if (model.downY < 0.0) {
                slideOffset = 0.0
            } else if (model.downY > (mScreenHeight - controllerSize)) {
                slideOffset = mScreenHeight - controllerSize
            } else {
                slideOffset = model.downY
            }
        }
    }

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

    func drawCircle() {
        launch {
            if (cx <= blockLeft) {
                isLeft = false
            }
            if (cx >= mScreenWidth * RACKET_POSITION_RATIO - mCircle && cx < mScreenWidth * RACKET_POSITION_RATIO +
                blockWidth) {
                if (checkTouchRacket(cy)) {
                    if (pointList.size == blockHorizontalNum * blockVerticalNum) {
                        isGameOver = true
                        tipText = model.textGameOver
                    }
                    isLeft = true
                }
            }
            if (cx <= blockLeft + Float64(blockHorizontalNum) * blockWidth + (Float64(blockHorizontalNum) - 1.0) *
                blockBorderWidth && cy > 0.0) {
                if (checkTouchBlock(cx, cy)) {
                    isLeft = false
                }
            } else if (cx >= mScreenWidth) {
                isGameOver = true
                tipText = model.textGameOver
            }
            if (cy <= 0.0) {
                angle = 180.0 - Float64(DEFAULT_ANGLE)
            } else if (cy > mScreenHeight - mCircle) {
                angle = 180.0 + Float64(DEFAULT_ANGLE)
            }
            if (isLeft) {
                cx = cx - offsetXY
            } else {
                cx = cx + offsetXY
            }
            cy = cy - tan(Float64.getPI() * angle / 180.0) * offsetXY
            return
        }
    }

    func drawRect() {
        launch {
            var column: Float64
            var row: Float64
            var i: Float64 = 0.0
            for (index in 0..rectList.size) {
                rectList.remove(0)
            }
            for (i in 0..(blockHorizontalNum * blockVerticalNum)) {
                row = floor(Float64(i / blockHorizontalNum))
                column = Float64(i % blockHorizontalNum)
                var flag: Bool = false
                for (index in 0..pointList.size) {
                    if (pointList[index].x == column && pointList[index].y == row) {
                        flag = true
                        break
                    }
                }
                if (flag) {
                    continue
                }
                var temp: RectParam = RectParam(i, column, row)
                rectList.append(temp)
                Color(0xe6ffffff)
            }
            return
        }
    }

    protected func checkTouchRacket(y: Float64) {
            var flag: Bool = false;
            var diffVal: Float64 = y - this.slideOffset;
            if (diffVal >= 0.0 && diffVal <= this.controllerSize) {
                flag = true
            }
            return flag

    }

    func checkTouchBlock(x: Float64, y: Float64): Bool {
            var columnX: Float64 = floor((x - floor(blockLeft)) / blockWidth)
            if (columnX == Float64(blockHorizontalNum)) {
                columnX = columnX - 1.0
            } else {
                columnX = columnX
            }
            var rowY: Float64 = floor(y / blockHeight)
            if (rowY == Float64(blockVerticalNum)) {
                rowY = rowY - 1.0
            } else {
                rowY = rowY
            }
            let p: ArrayList<TouchBlock> = ArrayList<TouchBlock>()
            p.add(TouchBlock(columnX, rowY))
            var flag: Bool = false
            for (pointListElement in pointList) {
                if (pointListElement.x == p[0].x && pointListElement.y == p[0].y) {
                    flag = true
                    break
                }
            }
            if (!flag) {
                pointList.add(p[0])
                drawRect()
            }
            return !flag

    }

    protected override func aboutToAppear() {
            blockHeight = (mScreenHeight) / 5.0 //5为砖块最大行数
            blockLeft = mScreenWidth * BLOCK_POSITION_RATIO
            blockWidth = mScreenWidth * BLOCK_WIDTH_RATIO
            cx = mScreenWidth * RACKET_POSITION_RATIO - mCircle
            cy = mScreenHeight / 2.0
            slideOffset = 0.0
            drawRect()
            gameTimer = Timer.repeat(0 * Duration.millisecond, (10.0 - speed) * Duration.millisecond,
                {
                => launch {
                    if (isDisposed) {
                        return
                    }
                    if (!isGameOver) {
                        drawCircle()
                    }
                }
            })

        blockHorizontalNum = blockHorizontalNum
    }

    protected override func aboutToDisappear(): Unit {
        isDisposed = true
        gameTimer?.cancel()
        gameTimer = Option<Timer>.None
    }

    func drawColor(x: Float64): UInt32 {
        if (initBackgroundColor.toUInt32() == Color.WHITE.toUInt32()) {
            if (x == 230.0) {
                return 0xef000000
            } else if (x == 1.0) {
                return 0xaa000000
            } else if (x == 0.0) {
                return 0xff000000
            } else {
                return 0x55000000
            }
        } else {
            if (x == 230.0) {
                return 0xefffffff
            } else if (x == 1.0) {
                return 0xaaffffff
            } else if (x == 0.0) {
                return 0xffffffff
            } else {
                return 0x55ffffff
            }
        }
    }

    func build() {
        Flex(FlexParams(direction: FlexDirection.Column, alignItems: ItemAlign.Start, justifyContent: FlexAlign.Start)) {
            Stack(Alignment.TopStart) {
                ForEach(
                    rectList,
                    itemGeneratorFunc: {
                        item: RectParam, idx: Int64 => Path().commands(
                            "M0 0 L${fp2px(blockWidth.fp).getOrThrow().value} 0 L${fp2px(blockWidth.fp).getOrThrow().value} ${fp2px((mScreenHeight / 5.0).fp).getOrThrow().value} L0 ${fp2px((mScreenHeight / 5.0).fp).getOrThrow().value}z"
                        ).fill(Color(drawColor(item.x))).strokeWidth(this.blockBorderWidth).translate(
                            x: item.x * this.blockWidth + this.blockLeft,
                            y: item.y * (this.mScreenHeight - 1.0) / Float64(blockVerticalNum),
                            z: 0.0
                        )
                    },
                    keyGeneratorFunc: {
                        item: RectParam, idx: Int64 => item.index.toString()
                    }
                )

                Circle(width: mCircle, height: mCircle).fill(Color(drawColor(230.0))).translate(
                    x: cx,
                    y: cy
                )
                Path().commands(
                    "M0 0 L${fp2px(this.blockWidth.fp).getOrThrow().value} 0 L${fp2px(this.blockWidth.fp).getOrThrow().value} ${fp2px(this.controllerSize.fp).getOrThrow().value} L0 ${fp2px(this.controllerSize.fp).getOrThrow().value}z"
                ).fill(Color(drawColor(230.0))).translate(
                    x: this.mScreenWidth * this.RACKET_POSITION_RATIO,
                    y: this.slideOffset
                )

                Text(tipText).width(100.percent).height(100.percent).textAlign(TextAlign.Center).fontSize(30).fontColor(
                    Color.WHITE)
            }.width(100.percent).height(mScreenHeight).backgroundColor(this.initBackgroundColor)
        }.width(100.percent).height(this.mScreenHeight)
    }
}

public class RectParam {
    var index: Int64 = 0
    var x: Float64 = 0.0
    var y: Float64 = 0.0

    public init(index: Int64, x: Float64, y: Float64) {
        this.index = index
        this.x = x
        this.y = y
    }
}

public class TouchBlock {
    var x: Float64 = 0.0
    var y: Float64 = 0.0

    public init(x: Float64, y: Float64) {
        this.x = x
        this.y = y
    }
}
