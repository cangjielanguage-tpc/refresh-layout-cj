/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights resvered.
 */
package smartrefresh.toprefresh

/**
 * Created on 2024/8/19
 */

enum LOCATION {
    // 0 1 2
    | HEAD | MIDDER | FOOT

    public operator func ==(that: LOCATION): Bool {
        match ((this, that)) {
            case (HEAD, HEAD) => true
            case (MIDDER, MIDDER) => true
            case (FOOT, FOOT) => true
            case _ => false
        }
    }

    public operator func !=(that: LOCATION): Bool {
        return !(this == that)
    }
}

enum REFRESHSTATE {
    //0 1 2 3
    | NONE | TOREFRESH | REFRESHING | REFRESHFINISH

    public operator func ==(that: REFRESHSTATE): Bool {
        match ((this, that)) {
            case (NONE, NONE) => true
            case (TOREFRESH, TOREFRESH) => true
            case (REFRESHING, REFRESHING) => true
            case (REFRESHFINISH, REFRESHFINISH) => true
            case _ => false
        }
    }

    public operator func !=(that: REFRESHSTATE): Bool {
        return !(this == that)
    }
}

enum RefreshPositionEnum {
    //0 1 2
    | TOP | BOTTOM | TOPANDBOTTOM
}


enum ClassicsSpinnerStyleEnum {
    //变换样式：Translate(平行移动 底部)、Scale（拉伸形变）、FixedBehind（固定在背后固定于顶部）
    //0  1   2
    | TRANSLATE | SCALE | FIXEDBEHIND

    public operator func ==(that: ClassicsSpinnerStyleEnum): Bool {
        match ((this, that)) {
            case (TRANSLATE, ClassicsSpinnerStyleEnum) => true
            case (SCALE, ClassicsSpinnerStyleEnum) => true
            case (FIXEDBEHIND, ClassicsSpinnerStyleEnum) => true
            case _ => false
        }
    }

    public operator func !=(that: ClassicsSpinnerStyleEnum): Bool {
        return !(this == that)
    }
}
