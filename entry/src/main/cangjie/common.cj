/**
 * Created on 2024/9/18
 */
package ohos_app_cangjie_entry

internal import ohos.router.*
import ohos.state_macro_manage.*
internal import smartrefresh.utils.*
internal import ohos.component.*
internal import ohos.base.*
import ohos.state_macro_manage.Builder

@Builder
public func TextBuilder(title: String) {
    Text(title)
    // 宽度
    .width(100.percent)
    // 文本颜色
    .fontColor(0x000000)
    // 背景颜色
    .backgroundColor(0xFFFFFF)
    // 字体大小
    .fontSize(25)
    //设置文字居中
    .textAlign(TextAlign.Center)
}

@Builder
public func ButtonBuilder(label: String,restrictPage: String) {
    Button(label).height(40).width(80.percent).shape(ShapeType.Capsule).fontColor(0xFFFFFF)
        //.backgroundColor(0xFF0000)
        .padding(5).align(Alignment.Center).margin(5).fontSize(13)
        .onClick {Router.push(url: restrictPage)}
}

public class CaseParamInt64{
    var value =None<Int64>
    var caseName: String = ""

    init(curValue: ?Int64, caseName: String) {
        this.value = curValue
        this.caseName = caseName
    }
    public func getValue():?Int64{
        return this.value
    }
}
public class CaseParamInt32{
    var value =None<Int32>
    var caseName: String = ""

    init(curValue: ?Int32, caseName: String) {
        this.value = curValue
        this.caseName = caseName
    }
    public func getValue():?Int32{
        return this.value
    }
}
public class CaseParamColor {
    var value =None<Color>
    var caseName: String = ""

    init(curValue: ?Color, caseName: String) {
        this.value = curValue
        this.caseName = caseName
    }
    public func getValue():?Color{
        return this.value
    }
}
public class CaseParamBool {
    var value =None<Bool>
    var caseName: String = ""

    init(curValue: ?Bool, caseName: String) {
        this.value = curValue
        this.caseName = caseName
    }
    public func getValue():?Bool{
        return this.value
    }
}
public class CaseParamDuration {
    var value =None<Duration>
    var caseName: String = ""

    init(curValue: ?Duration, caseName: String) {
        this.value = curValue
        this.caseName = caseName
    }
    public func getValue():?Duration{
        return this.value
    }
}
public class CaseParamFloat64 {
    var value =None<Float64>
    var caseName: String = ""

    init(curValue: ?Float64, caseName: String) {
        this.value = curValue
        this.caseName = caseName
    }
    public func getValue():?Float64{
        return this.value
    }
}
public class CaseParamStoreHouseDemandEnum {
    var value =None<StoreHouseDemandEnum>
    var caseName: String = ""

    init(curValue: ?StoreHouseDemandEnum, caseName: String) {
        this.value = curValue
        this.caseName = caseName
    }
    public func getValue():?StoreHouseDemandEnum{
        return this.value
    }
}

public class CaseParamLength {
    var value =None<Length>
    var caseName: String = ""

    init(curValue: ?Length, caseName: String) {
        this.value = curValue
        this.caseName = caseName
    }
    public func getValue():?Length{
        return this.value
    }
}

public class CaseParamSpinnerStyleEnum {
    var value =None<SpinnerStyleEnum>
    var caseName: String = ""

    init(curValue: ?SpinnerStyleEnum, caseName: String) {
        this.value = curValue
        this.caseName = caseName
    }
    public func getValue():?SpinnerStyleEnum{
        return this.value
    }
}
public class CaseParamString {
    var value =None<String>
    var caseName: String = ""

    init(curValue: ?String, caseName: String) {
        this.value = curValue
        this.caseName = caseName
    }
    public func getValue():?String{
        return this.value
    }
}
public class CaseParamCallBack <: ToString {
    var value =None<()->Unit>
    var caseName: String = ""

    init(curValue: ?()->Unit, caseName: String) {
        this.value = curValue
        this.caseName = caseName
    }
    public func getValue():?()->Unit{
        return this.value
    }
    public func toString():String{
        return "CaseParamCallBack toString"
    }
}



