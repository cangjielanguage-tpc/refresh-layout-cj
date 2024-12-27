/**
 * Created on 2024/9/18
 */
package ohos_app_cangjie_entry

import ohos.state_macro_manage.*
internal import ohos.prompt_action.PromptAction
import smartrefresh.toprefresh.*
internal import ohos.base.*
internal import ohos.component.*
internal import ohos.state_manage.*

@Entry
@Component
class HLTCaseBezierCircle {
    @State var pageTitle:String="BezierCircle 测试页面"

    func build() {
        Column {
            TextBuilder(this.pageTitle)
            Scroll() {
                Column {
                    ForEach(
                        case_BezierCircle,
                        itemGeneratorFunc: {
                            item: Array<String>, idx: Int64 =>ButtonBuilder("${idx}_${item[0]}",item[1])
                        }
                    )
                }
                .width(100.percent)
            }
            .scrollable(ScrollDirection.Vertical)
        }
    }

}