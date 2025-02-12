package ohos_app_cangjie_entry

import ohos.state_macro_manage.*
import ohos.state_manage.*

//import ohos.hybrid_base.*
import cj_res_entry.app

import tpc.UIKit.*

//import ohos.ark_interop.JSInteropNativeError
//import ohos.ark_interop_helper.*

import std.time.Duration
import std.time.DurationExtension

//import ohos.prompt_action.*
//import refreshlayout.base.*
//import refreshlayout.bezierradar.*
import ohos_app_cangjie_entry.pages.*

import std.sync.Timer
import std.sync.CatchupStyle
import ohos.hilog.Hilog

@HybridComponentEntry
@Component
class Index {
    @State
    var msg: String = "Hello"

    var routerStack: NavPathStack = NavPathStack()

    @Builder
    func pageMap(name: String) {
    	if (name == "BezierCircleSample") {
            BezierCircleSample()
    	} else if (name == "ClassicsSample") {
            ClassicsSample()
    	} else if (name == "MaterialRefreshSample") {
            MaterialRefreshSample()
    	} else if (name == "BezierRadarSample") {
            BezierRadarSample()
    	} else if (name == "FlyRefreshStylePage") {
            FlyRefreshStylePage()
    	} else if (name == "PhoenixSample") {
            PhoenixSample()
    	} else if (name == "TaurusSample") {
            TaurusSample()
    	}  else {
//            PageOne()
    	}
    }

    public func build() {
        Navigation(routerStack) {
            Button("ClassicsSample 测试").onClick {
                =>
                    // NavPathInfo(name: String, param: String, onPop: (Class-PopInfo) -> Unit, isEntry: Bool = false)
                    routerStack.pushPath(NavPathInfo(name: "ClassicsSample", param: "跳转传递String类型参数"))
            }.width(100.percent).padding(10).margin(10)
            Button("MaterialRefreshSample 测试").onClick {
                =>
                    // NavPathInfo(name: String, param: String, onPop: (Class-PopInfo) -> Unit, isEntry: Bool = false)
                    routerStack.pushPath(NavPathInfo(name: "MaterialRefreshSample", param: "跳转传递String类型参数"))
            }.width(100.percent).padding(10).margin(10)
            Button("BezierCircleSample 测试").onClick {
                =>
                    // NavPathInfo(name: String, param: String, onPop: (Class-PopInfo) -> Unit, isEntry: Bool = false)
                    routerStack.pushPath(NavPathInfo(name: "BezierCircleSample", param: "跳转传递String类型参数"))
            }.width(100.percent).padding(10).margin(10)
            Button("BezierRadarSample 测试").onClick {
                =>
                    // NavPathInfo(name: String, param: String, onPop: (Class-PopInfo) -> Unit, isEntry: Bool = false)
                    routerStack.pushPath(NavPathInfo(name: "BezierRadarSample", param: "跳转传递String类型参数"))
            }.width(100.percent).padding(10).margin(10)
            Button("FlyRefreshStylePage 测试").onClick {
                =>
                    // NavPathInfo(name: String, param: String, onPop: (Class-PopInfo) -> Unit, isEntry: Bool = false)
                    routerStack.pushPath(NavPathInfo(name: "FlyRefreshStylePage", param: "跳转传递String类型参数"))
            }.width(100.percent).padding(10).margin(10)
            Button("PhoenixSample 测试").onClick {
                =>
                    // NavPathInfo(name: String, param: String, onPop: (Class-PopInfo) -> Unit, isEntry: Bool = false)
                    routerStack.pushPath(NavPathInfo(name: "PhoenixSample", param: "跳转传递String类型参数"))
            }.width(100.percent).padding(10).margin(10)
            Button("TaurusSample 测试").onClick {
                =>
                    // NavPathInfo(name: String, param: String, onPop: (Class-PopInfo) -> Unit, isEntry: Bool = false)
                    routerStack.pushPath(NavPathInfo(name: "TaurusSample", param: "跳转传递String类型参数"))
            }.width(100.percent).padding(10).margin(10)
            Button("a 测试").onClick {
                =>
                    // NavPathInfo(name: String, param: String, onPop: (Class-PopInfo) -> Unit, isEntry: Bool = false)
                    routerStack.pushPath(NavPathInfo(name: "a", param: "跳转传递String类型参数"))
            }.width(100.percent).padding(10).margin(10)
        }
        .navDestination(bind<String>(pageMap, this))
//        .onNavigationModeChange({ state => })
//        .customNavContentTransition({ from, to, op => None })
//        .ignoreLayoutSafeArea([LayoutSafeAreaType.SYSTEM, LayoutSafeAreaType.SYSTEM], [LayoutSafeAreaEdge.TOP, LayoutSafeAreaEdge.TOP])

    }
}
