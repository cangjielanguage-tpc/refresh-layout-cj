/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.storehouse

import ohos.state_macro_manage.*

@Component
public class StoreHouse {
    @State
    var smartModel: StoreHouseModel = StoreHouseModel()
    @State
    var storeHouseModel: StoreHouseHeaderModel = StoreHouseHeaderModel()
    @State
    var refresh: Bool = false
    @State
    var whiteIndex: Int64 = 0
    @State
    var pathValueArraySize: Int64 = 0
    @State
    var whiteIndexCommandStr: String = "M24.5 1 L1 1"
    @State
    var whiteIndexCommandStrOne: String = "M24.5 1 L1 1"
    @State
    var whiteIndexCommandStrTwo: String = "M24.5 1 L1 1"
    @State
    var whiteIndexCommandStrThree: String = "M24.5 1 L1 1"

    private var beforeDemand: String = "E"
    private var beforeColor: Color = Color(0x000000)

    private var drawTimer: ?Timer = None

    // 是否可以刷新，已经在刷新中为false，可以刷新为true
    var refreshCanStart: Bool = true

    // 动画刷新速率，30ms刷新一次
    var timerRefreshRate: Duration = 30 * Duration.millisecond
    // 记录结束动画持续时长
    var endAnimationTime: Duration = 0 * Duration.millisecond
    var headerRefreshTimer: ?Timer = None
    private var multiple3: Float64 = 3.0

    protected override func aboutToAppear(): Unit {
        multiple3 = pxTovpRes()
//        initDemand()
        smartModel.setHeaderDrawStartFunc({
            => setRefreshInterval()
        })
        smartModel.setHeaderToRefreshDrawStartFunc({
            =>
            storeHouseModel.clearArray()
            initDemand()
        })
        if (smartModel.initRefreshing) {
            smartModel.headerDrawStartFunc()
            smartModel.initRefreshing = false
        }
    }

    func initDemand(): Unit {
        storeHouseModel.setBackgroundShadowColor(smartModel.getBackgroundShadowColor())
        // 根据smartModel的Demand的值，初始化storeHouseModel的Demand的值
        storeHouseModel.setDemand(smartModel.getDemand())
        match (smartModel.getDemand()) {
            case DEMAND_C =>
                storeHouseModel.setMargin(7.7 * multiple3)
                storeHouseModel.setScale(4.0)
            case DEMAND_E =>
                storeHouseModel.setMargin(10.77 * multiple3)
                storeHouseModel.setScale(1.5)
                storeHouseModel.setContentString("StoreHouse")
            case DEMAND_I =>
                storeHouseModel.setMargin(4.6 * multiple3)
                storeHouseModel.setScale(7.0)
            case DEMAND_T =>
                storeHouseModel.setMargin(10.0 * multiple3)
                storeHouseModel.setScale(4.0)
            case DEMAND_N =>
                storeHouseModel.setMargin(10.0 * multiple3)
                storeHouseModel.setScale(1.5)
                storeHouseModel.setContentString("3.1415926")
            case _ => ()
        }
        storeHouseModel.updateDemand()
        pathValueArraySize = storeHouseModel
            .pathValueArray
            .size
    }

    func stopRefresh(): Unit {
        storeHouseModel.clearArray()
        whiteIndex = 0
        smartModel.headerDrawStopFunc()
    }

    func actuator(): Unit {
        Timer.once(
            100 * Duration.millisecond,
            {
                =>spawn (Main) {
                if (smartModel.refreshState == RefreshStateEnum.NONE_REFRESH) {
                    stopRefresh()
                    smartModel.headerDrawStopFunc()
                    return
                }

                if (smartModel.refreshState == RefreshStateEnum.TO_REFRESH || whiteIndex >= pathValueArraySize) {
                    whiteIndex = 0
                } else if (smartModel.refreshState == RefreshStateEnum.REFRESHING) {
                    whiteIndexCommandStr = storeHouseModel.pathValueArray[whiteIndex]
                    whiteIndex++
                    if (whiteIndex >= pathValueArraySize) {
                        whiteIndexCommandStrOne = ""
                        whiteIndexCommandStrTwo = ""
                        whiteIndexCommandStrThree = ""
//                        actuator()
                    } else {
//                        launch {
//                            whiteIndexCommandStrOne = storeHouseModel.pathValueArray[whiteIndex]
//                        }
                        whiteIndexCommandStrOne = storeHouseModel.pathValueArray[whiteIndex]
                        whiteIndex++
                    }

                    if (whiteIndex >= pathValueArraySize) {
                        whiteIndexCommandStrTwo = ""
                        whiteIndexCommandStrThree = ""
//                        actuator()
//                        return
                    } else {
//                        launch {
//                            whiteIndexCommandStrTwo = storeHouseModel.pathValueArray[whiteIndex]
//                        }
                        whiteIndexCommandStrTwo = storeHouseModel.pathValueArray[whiteIndex]
                        whiteIndex++
                    }

                    if (whiteIndex >= pathValueArraySize) {
                        whiteIndexCommandStrThree = ""
//                        actuator()
//                        return
                    } else {
//                        launch {
//                            whiteIndexCommandStrThree = storeHouseModel.pathValueArray[whiteIndex]
//                        }
                        whiteIndexCommandStrThree = storeHouseModel.pathValueArray[whiteIndex]
                        whiteIndex++
                    }
                }
                if (smartModel.refreshState == REFRESH_FINISH) { // 刷新完成后
                    stopRefresh()
                    smartModel.headerDrawStopFunc()
                    return
                } else {
                    refresh = !refresh
                    actuator()
                }
            }
            }
        )
    }

    func setRefreshInterval(): Unit {
        initDemand()
        actuator()
    }

    func build() {
        Flex(FlexParams(justifyContent: FlexAlign.Center)) {
            Row() {
//                if (smartModel.refreshState == RefreshStateEnum.REFRESHING) {
                if (smartModel.refreshState == RefreshStateEnum.REFRESHING) {
                    Stack(Alignment.TopStart) {
                        ForEach(
                            storeHouseModel.pathValueArray,
                            itemGeneratorFunc: {
                                item: String, index: Int64 => Path()
                                    .commands(item)
                                    .stroke(smartModel.textColor)
                                    .strokeWidth(3.0)
                            }
                        )
                        Path()
                            .commands(whiteIndexCommandStr)
                            .stroke(Color.WHITE)
                            .strokeWidth(3.0)
                        Path()
                            .commands(whiteIndexCommandStrOne)
                            .stroke(Color.WHITE)
                            .strokeWidth(3.0)
                        Path()
                            .commands(whiteIndexCommandStrTwo)
                            .stroke(Color.WHITE)
                            .strokeWidth(3.0)
                        Path()
                            .commands(whiteIndexCommandStrThree)
                            .stroke(Color.WHITE)
                            .strokeWidth(3.0)
                    }
                } else if (smartModel.refreshState == RefreshStateEnum.TO_REFRESH) {
//                    Stack(Alignment.TopStart) {
                    Stack(Alignment.TopStart) {
                        ForEach(
                            storeHouseModel.pathValueArray,
                            itemGeneratorFunc: {
                                item: String, index: Int64 => Path()
                                    .commands(item)
//                                    .stroke(Color.GRAY)
                                    .stroke(Color.GRAY)
                                    .strokeWidth(3.0)
                                    .rotate(x: 0.0, y: 0.0, z: 1.0, angle: getRotateAngle(index), centerX: 10.percent,
                                        centerY: 10.percent)
                                    .translate(x: 0.0, y: getTranslateY(index))
                            }
                        )
                    }
                }
            }.margin(top: storeHouseModel.margin)
        }
            .width(100.percent)
            .height(100.percent)
            .backgroundColor(smartModel.getBackgroundShadowColor())
    }

    private func getRotateAngle(item: Int64): Float32 {
        var angle = -67.7 * multiple3 + smartModel.getOffset() * 61.5 * multiple3 + (24.6 * multiple3 - (1.5 * Float64(item)))
        if (angle >= 0.0) {
            return 0.0
        } else {
            return Float32(angle)
        }
    }

    private func getTranslateY(item: Int64): Float64 {
        var y = -98.5 * multiple3 + smartModel.getOffset() * 123.0 * multiple3 + (24.6 * multiple3 - (4.0 * Float64(item)))
        if (y >= 0.0) {
            return 0.0
        } else {
            return y
        }
    }
}

@Observed
public class StoreHouseHeaderModel {
    @Publish
    var sourceArrays: Array<Array<UInt8>> = [
        // A
        [24, 0, 1, 22, 1, 22, 1, 72, 24, 0, 47, 22, 47, 22, 47, 72, 1, 48, 47, 48],
        // B
        [0, 0, 0, 72, 0, 0, 37, 0, 37, 0, 47, 11, 47, 11, 47, 26, 47, 26, 38, 36, 38, 36, 0, 36, 38, 36, 47, 46, 47, 46,
            47, 61, 47, 61, 38, 71, 37, 72, 0, 72],
        // C
        [47, 0, 0, 0, 0, 0, 0, 72, 0, 72, 47, 72],
        // D
        [0, 0, 0, 72, 0, 0, 24, 0, 24, 0, 47, 22, 47, 22, 47, 48, 47, 48, 23, 72, 23, 72, 0, 72],
        // E
        [0, 0, 0, 72, 0, 0, 47, 0, 0, 36, 37, 36, 0, 72, 47, 72],
        // F
        [0, 0, 0, 72, 0, 0, 47, 0, 0, 36, 37, 36],
        // G
        [47, 23, 47, 0, 47, 0, 0, 0, 0, 0, 0, 72, 0, 72, 47, 72, 47, 72, 47, 48, 47, 48, 24, 48],
        // H
        [0, 0, 0, 72, 0, 36, 47, 36, 47, 0, 47, 72],
        // I
        [0, 0, 47, 0, 24, 0, 24, 72, 0, 72, 47, 72],
        // J
        [47, 0, 47, 72, 47, 72, 24, 72, 24, 72, 0, 48],
        // K
        [0, 0, 0, 72, 47, 0, 3, 33, 3, 38, 47, 72],
        // L
        [0, 0, 0, 72, 0, 72, 47, 72],
        // M
        [0, 0, 0, 72, 0, 0, 24, 23, 24, 23, 47, 0, 47, 0, 47, 72],
        // N
        [0, 0, 0, 72, 0, 0, 47, 72, 47, 72, 47, 0],
        // O
        [0, 0, 0, 72, 0, 72, 47, 72, 47, 72, 47, 0, 47, 0, 0, 0],
        // P
        [0, 0, 0, 72, 0, 0, 47, 0, 47, 0, 47, 36, 47, 36, 0, 36],
        // Q
        [0, 0, 0, 72, 0, 72, 23, 72, 23, 72, 47, 48, 47, 48, 47, 0, 47, 0, 0, 0, 24, 28, 47, 71],
        // R
        [0, 0, 0, 72, 0, 0, 47, 0, 47, 0, 47, 36, 47, 36, 0, 36, 0, 37, 47, 72],
        // S
        [47, 0, 0, 0, 0, 0, 0, 36, 0, 36, 47, 36, 47, 36, 47, 72, 47, 72, 0, 72],
        // T
        [0, 0, 47, 0, 24, 0, 24, 72],
        // U
        [0, 0, 0, 72, 0, 72, 47, 72, 47, 72, 47, 0],
        // V
        [0, 0, 24, 72, 24, 72, 47, 0],
        // W
        [0, 0, 0, 72, 0, 72, 24, 49, 24, 49, 47, 72, 47, 72, 47, 0],
        // X
        [0, 0, 47, 72, 47, 0, 0, 72],
        // Y
        [0, 0, 24, 23, 47, 0, 24, 23, 24, 23, 24, 72],
        // Z
        [0, 0, 47, 0, 47, 0, 0, 72, 0, 72, 47, 72],
        // 0
        [0, 0, 0, 72, 0, 72, 47, 72, 47, 72, 47, 0, 47, 0, 0, 0],
        // 1
        [24, 0, 24, 72],
        // 2
        [0, 0, 47, 0, 47, 0, 47, 36, 47, 36, 0, 36, 0, 36, 0, 72, 0, 72, 47, 72],
        // 3
        [0, 0, 47, 0, 47, 0, 47, 36, 47, 36, 0, 36, 47, 36, 47, 72, 47, 72, 0, 72],
        // 4
        [0, 0, 0, 36, 0, 36, 47, 36, 47, 0, 47, 72],
        // 5
        [0, 0, 0, 36, 0, 36, 47, 36, 47, 36, 47, 72, 47, 72, 0, 72, 0, 0, 47, 0],
        // 6
        [0, 0, 0, 72, 0, 72, 47, 72, 47, 72, 47, 36, 47, 36, 0, 36],
        // 7
        [0, 0, 47, 0, 47, 0, 47, 72],
        // 8
        [0, 0, 0, 72, 0, 72, 47, 72, 47, 72, 47, 0, 47, 0, 0, 0, 0, 36, 47, 36],
        // 9
        [47, 0, 0, 0, 0, 0, 0, 36, 0, 36, 47, 36, 47, 0, 47, 72],
        // blank
        [],
        // -
        [0, 36, 47, 36],
        // .
        [24, 60, 24, 72]
    ]

    @Publish
    var contentTrademark: Array<UInt8> = [22, 0, 0, 30, 22, 0, 30, 0, 30, 0, 52, 30, 0, 30, 26, 30, 60, 0, 60, 15, 60,
        15, 60, 30, 60, 15, 85, 15, 85, 15, 108, 0, 85, 15, 108, 30, 117, 0, 147, 0, 147, 0, 177, 0, 147, 0, 147, 32,
        198, 0, 176, 30, 198, 0, 206, 0, 206, 0, 228, 30, 176, 30, 202, 30]

    @Publish
    var contentChinese: Array<UInt8> = [0, 17, 30, 17, 30, 17, 30, 47, 25, 40, 30, 47, 15, 2, 10, 47, 35, 17, 35, 44, 35,
        17, 62, 17, 62, 17, 62, 44, 35, 44, 62, 44, 80, 7, 100, 7, 73, 17, 120, 17, 90, 0, 90, 17, 75, 24, 100, 24, 90,
        17, 75, 37, 75, 37, 105, 35, 90, 27, 90, 57, 75, 47, 105, 45, 105, 2, 120, 57, 117, 4, 123, 12, 123, 40, 105, 54,
        135, 17, 140, 32, 135, 17, 185, 17, 185, 17, 180, 32, 140, 32, 180, 32, 160, 0, 160, 57]

    @Publish
    var contentIcon: Array<UInt8> = [0, 35, 12, 42, 12, 42, 24, 35, 24, 35, 12, 28, 0, 35, 12, 28, 0, 21, 12, 28, 12, 28,
        24, 21, 24, 35, 24, 21, 24, 21, 12, 14, 0, 21, 12, 14, 0, 21, 0, 7, 12, 14, 0, 7, 12, 14, 24, 7, 24, 7, 12, 0, 0,
        7, 12, 0]

    @Publish // 字母、数字和符号的绘制坐标集合
    var resourceMap: HashMap<String, Array<UInt8>> = HashMap<String, Array<UInt8>>()

    @Publish // 处理后的绘制路径索引号码集合
    var pathKeyArray: ArrayList<Int64> = ArrayList<Int64>()

    @Publish // 处理后的绘制路径集合
    var pathValueArray: ArrayList<String> = ArrayList<String>()

    @Publish // 处理后的绘制路径和索引号码集合
    var pathArray: ArrayList<Int64> = ArrayList<Int64>()

    @Publish // 时间间隔
    var interval: Int64 = 66

    @Publish // C:中文 E:英文 I:图标 T:商标 N:数字
    var demand: StoreHouseDemandEnum = DEMAND_E

    @Publish
    var backgroundColor: Color = Color(0x000000)

    @Publish // 可修改的字符串，只有资源集合里有对应的绘制路径才能显示
    var contentString: String = "StoreHouse"

    @Publish
    var margin: Float64 = 35.0

    @Publish
    var scale: Float64 = 0.5

    func updateDemand(): Unit {
        match (demand) {
            case DEMAND_C => fillFromArray(contentChinese, scale)
            case DEMAND_I => fillFromArray(contentIcon, scale)
            case DEMAND_T => fillFromArray(contentTrademark, scale)
            case DEMAND_N => fillFromMap(contentString, scale)
            case DEMAND_E => fillFromMap(contentString, scale)
            case _ => ()
        }
    }

    func clearArray(): Unit {
        pathKeyArray.clear()
        pathValueArray.clear()
        resourceMap.clear()
    }

    // 传入的多个字母、数字、符号的字符串经过查找后组合成完整路径坐标
    private func fillFromMap(content: String, scale: Float64): Unit {
        createMap()
        var index: Int64 = 0
        var charArray = content
            .toAsciiUpper()
            .runes()
        for (charData in charArray) {
            if (let Some(value) <- resourceMap.get(charData.toString())) {
                var charPath: Array<UInt8> = value
                for (i in 0..charPath.size / 4) {
                    let x1: Float64 = Float64(charPath[i * 4]) + Float64(interval * index)
                    let y1: Float64 = Float64(charPath[i * 4 + 1])
                    let x2: Float64 = Float64(charPath[i * 4 + 2]) + Float64(interval * index)
                    let y2: Float64 = Float64(charPath[i * 4 + 3])
                    let path: String = "M${scale * x1 + 1.0} ${Int64(scale * y1 + 1.0)} L${scale * x2 + 1.0} ${Int64(scale * y2 + 1.0)} "
                    pathValueArray.add(path)
                }
                index++
            } else {
                // 打印数据或者抛出异常,当前字符不识别
            }
        }
    }

    // 传入数组是完整的要显示的内容的路径坐标
    private func fillFromArray(array: Array<UInt8>, scale: Float64): Unit {
        var index: Int64 = -1
        for (i in 0..array.size / 4) {
            let x1: Float64 = Float64(array[i * 4])
            let y1: Float64 = Float64(array[i * 4 + 1])
            let x2: Float64 = Float64(array[i * 4 + 2])
            let y2: Float64 = Float64(array[i * 4 + 3])

            let path: String = "M${scale * x1 + 1.0} ${scale * y1 + 1.0} L${scale * x2 + 1.0} ${scale * y2 + 1.0} "
            pathValueArray.add(path)
            index++
            pathKeyArray.add(index)
        }
    }

    // 字母、数字、符号集合填充数据
    private func createMap(): Unit {
        resourceMap.add("A", sourceArrays[0])
        resourceMap.add("B", sourceArrays[1])
        resourceMap.add("C", sourceArrays[2])
        resourceMap.add("D", sourceArrays[3])
        resourceMap.add("E", sourceArrays[4])
        resourceMap.add("F", sourceArrays[5])
        resourceMap.add("G", sourceArrays[6])
        resourceMap.add("H", sourceArrays[7])
        resourceMap.add("I", sourceArrays[8])
        resourceMap.add("J", sourceArrays[9])
        resourceMap.add("K", sourceArrays[10])
        resourceMap.add("L", sourceArrays[11])
        resourceMap.add("M", sourceArrays[12])
        resourceMap.add("N", sourceArrays[13])
        resourceMap.add("O", sourceArrays[14])
        resourceMap.add("P", sourceArrays[15])
        resourceMap.add("Q", sourceArrays[16])
        resourceMap.add("R", sourceArrays[17])
        resourceMap.add("S", sourceArrays[18])
        resourceMap.add("T", sourceArrays[19])
        resourceMap.add("U", sourceArrays[20])
        resourceMap.add("V", sourceArrays[21])
        resourceMap.add("W", sourceArrays[22])
        resourceMap.add("X", sourceArrays[23])
        resourceMap.add("Y", sourceArrays[24])
        resourceMap.add("Z", sourceArrays[25])
        resourceMap.add("0", sourceArrays[26])
        resourceMap.add("1", sourceArrays[27])
        resourceMap.add("2", sourceArrays[28])
        resourceMap.add("3", sourceArrays[29])
        resourceMap.add("4", sourceArrays[30])
        resourceMap.add("5", sourceArrays[31])
        resourceMap.add("6", sourceArrays[32])
        resourceMap.add("7", sourceArrays[33])
        resourceMap.add("8", sourceArrays[34])
        resourceMap.add("9", sourceArrays[35])
        resourceMap.add(" ", sourceArrays[36])
        resourceMap.add("-", sourceArrays[37])
        resourceMap.add(".", sourceArrays[38])
    }

    func getScale(): Float64 {
        return scale
    }

    func setScale(scale: Float64): StoreHouseHeaderModel {
        this.scale = scale / 3.0
        return this
    }

    func getMargin(): Float64 {
        return margin
    }

    func setMargin(margin: Float64): StoreHouseHeaderModel {
        this.margin = margin
        return this
    }

    func getDemand(): StoreHouseDemandEnum {
        return demand
    }

    func setDemand(demand: StoreHouseDemandEnum): StoreHouseHeaderModel {
        this.demand = demand
        return this
    }

    func getBackgroundShadowColor(): Color {
        return backgroundColor
    }

    func setBackgroundShadowColor(color: Color): StoreHouseHeaderModel {
        backgroundColor = color
        return this
    }

    func getContentString(): String {
        return contentString
    }

    func setContentString(contentString: String): StoreHouseHeaderModel {
        this.contentString = contentString
        return this
    }
}
