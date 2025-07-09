/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.utils

internal import ohos.base.*
internal import ohos.component.*
internal import ohos.state_manage.*

/**
 * Created on 2024/8/19
 */
public enum RefreshLocationEnum {
    | HEAD
    | MIDDER
    | FOOT

    public operator func ==(that: RefreshLocationEnum): Bool {
        match ((this, that)) {
            case (HEAD, HEAD) => true
            case (MIDDER, MIDDER) => true
            case (FOOT, FOOT) => true
            case _ => false
        }
    }

    public operator func !=(that: RefreshLocationEnum): Bool {
        return !(this == that)
    }
}

public enum RefreshStateEnum {
    | NONE_REFRESH
    | TO_REFRESH
    | REFRESHING
    | REFRESH_FINISH

    public operator func ==(that: RefreshStateEnum): Bool {
        match ((this, that)) {
            case (NONE_REFRESH, NONE_REFRESH) => true
            case (TO_REFRESH, TO_REFRESH) => true
            case (REFRESHING, REFRESHING) => true
            case (REFRESH_FINISH, REFRESH_FINISH) => true
            case _ => false
        }
    }

    public operator func !=(that: RefreshStateEnum): Bool {
        return !(this == that)
    }
}

public enum RefreshPositionEnum {
    | TOP
    | BOTTOM
    | TOP_AND_BOTTOM

    public operator func ==(that: RefreshPositionEnum): Bool {
        match ((this, that)) {
            case (TOP, TOP) => true
            case (BOTTOM, BOTTOM) => true
            case (TOP_AND_BOTTOM, TOP_AND_BOTTOM) => true
            case _ => false
        }
    }

    public operator func !=(that: RefreshPositionEnum): Bool {
        return !(this == that)
    }
}

// 下拉变换样式
public enum SpinnerStyleEnum {
    | TRANSLATE // 平行移动 底部
    | SCALE // 拉伸形变
    | FIXED_BEHIND // 固定在背后固定于顶部

    public operator func ==(that: SpinnerStyleEnum): Bool {
        match ((this, that)) {
            case (TRANSLATE, TRANSLATE) => true
            case (SCALE, SCALE) => true
            case (FIXED_BEHIND, FIXED_BEHIND) => true
            case _ => false
        }
    }

    public operator func !=(that: SpinnerStyleEnum): Bool {
        return !(this == that)
    }
}

public enum StoreHouseDemandEnum {
    | DEMAND_C
    | DEMAND_I
    | DEMAND_T
    | DEMAND_N
    | DEMAND_E

    public operator func ==(that: StoreHouseDemandEnum): Bool {
        match ((this, that)) {
            case (DEMAND_C, DEMAND_C) => true
            case (DEMAND_I, DEMAND_I) => true
            case (DEMAND_T, DEMAND_T) => true
            case (DEMAND_N, DEMAND_N) => true
            case (DEMAND_E, DEMAND_E) => true
            case _ => false
        }
    }

    public operator func !=(that: StoreHouseDemandEnum): Bool {
        return !(this == that)
    }
}

// 通用显隐判断方法
public func funcIsVisible(b: Bool): Visibility {
    if (b) {
        Visibility.Visible
    } else {
        Visibility.None
    }
}

/**
 * 获取当前手机的px/vp的比值
 */
public func pxTovpRes(): Float64 {
    var pxTovp: Float64 = 0.0
    let optValue: Float64 = 55.0
    let res = px2vp(optValue.px).getOrThrow().value
    pxTovp = optValue / res
    return pxTovp
}

public enum GameStateEnum{
    |NONE // 游戏未开始
    |START // 游戏开始 - 游戏中
    |END // 游戏结束

    public operator func ==(that: GameStateEnum): Bool {
        match ((this, that)) {
            case (NONE, NONE) => true
            case (START, START) => true
            case (END, END) => true
            case _ => false
        }
    }

    public operator func !=(that: GameStateEnum): Bool {
        return !(this == that)
    }
}