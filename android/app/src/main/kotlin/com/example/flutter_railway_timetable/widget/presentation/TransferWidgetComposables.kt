package com.example.flutter_railway_timetable.widget.presentation

import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.ColorFilter
import androidx.glance.GlanceModifier
import androidx.glance.Image
import androidx.glance.ImageProvider
import androidx.glance.action.Action
import androidx.glance.action.clickable
import androidx.glance.appwidget.cornerRadius
import androidx.glance.background
import androidx.glance.color.ColorProvider
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.Column
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxHeight
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.layout.size
import androidx.glance.layout.width
import androidx.glance.semantics.contentDescription
import androidx.glance.semantics.semantics
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextDecoration
import androidx.glance.text.TextStyle
import androidx.glance.unit.ColorProvider
import com.example.flutter_railway_timetable.R
import com.example.flutter_railway_timetable.widget.domain.entity.PickerStation
import com.example.flutter_railway_timetable.widget.domain.entity.RailwaySystem
import com.example.flutter_railway_timetable.widget.domain.entity.TransferDirection
import com.example.flutter_railway_timetable.widget.domain.entity.TransferRoute
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStation

// 一個鐵路系統的顏色，淺色用設計稿的文字深色版，深色模式換成較亮的同色系。
// 台鐵與高鐵小工具的 Palette 只有淺色，所以轉乘另外一組。
internal data class TransferPalette(
    val text: ColorProvider,
    val soft: ColorProvider,
    val onText: ColorProvider,
)

private val traPalette = TransferPalette(
    text = ColorProvider(day = Color(0xFF245E9C), night = Color(0xFF9CC8F0)),
    soft = ColorProvider(day = Color(0xFFE3EEF9), night = Color(0xFF1D3A56)),
    onText = ColorProvider(day = Color.White, night = Color(0xFF0F2438)),
)

private val thsrPalette = TransferPalette(
    text = ColorProvider(day = Color(0xFFA8530F), night = Color(0xFFF5B97F)),
    soft = ColorProvider(day = Color(0xFFFBEEDF), night = Color(0xFF50300F)),
    onText = ColorProvider(day = Color.White, night = Color(0xFF331C06)),
)

// 固定的日夜兩色，不用 GlanceTheme 的動態色，底色才不會跟著桌布變。
private val widgetBackground = ColorProvider(day = Color.White, night = Color(0xFF1C1B1F))
private val primaryText = ColorProvider(day = Color(0xFF1F2937), night = Color(0xFFE6E1E5))
private val secondaryText = ColorProvider(day = Color(0xFF6B7280), night = Color(0xFFA8A9B0))
private val controlBackground = ColorProvider(day = Color(0xFFF3F4F6), night = Color(0xFF2E2F36))

private val RailwaySystem.palette: TransferPalette
    get() = when (this) {
        RailwaySystem.TR -> traPalette
        RailwaySystem.HSR -> thsrPalette
    }

// 未設定與路線設定共用；showTimetableAction 是 null 表示三站還沒選齊。
@Composable
internal fun TransferRouteContent(
    route: TransferRoute,
    reverseAction: Action,
    pickFromAction: Action,
    pickTransferStationAction: Action,
    pickToAction: Action,
    showTimetableAction: Action?,
) {
    val first = route.direction.firstSystem
    val second = route.direction.secondSystem
    Column(
        modifier = GlanceModifier
            .fillMaxSize()
            .background(widgetBackground)
            .padding(14.dp)
    ) {
        RouteHeader(
            direction = route.direction,
            caption = if (showTimetableAction != null) "路線設定" else "尚未設定",
            reverseAction = reverseAction
        )
        Spacer(GlanceModifier.height(4.dp))
        StationRow(first.displayName, first, "出發站", route.from?.name, pickFromAction)
        RowDivider()
        StationRow(
            tag = "轉乘",
            system = second,
            label = "轉乘站",
            value = route.transferStation?.let { transferStationLabel(it, route.direction) },
            action = pickTransferStationAction
        )
        RowDivider()
        StationRow(second.displayName, second, "到達站", route.to?.name, pickToAction)
        Spacer(GlanceModifier.defaultWeight())
        if (showTimetableAction == null) {
            Text(text = "選好三站後才會顯示班次", style = captionStyle())
        } else {
            Row(
                modifier = GlanceModifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(text = "點選車站可更換", style = captionStyle())
                Spacer(GlanceModifier.defaultWeight())
                ShowTimetableButton(first.palette, showTimetableAction)
            }
        }
    }
}

@Composable
internal fun TransferTimetableContent(
    direction: TransferDirection,
    timetable: TransferScreen.Timetable,
    setupAction: Action,
    reverseAction: Action,
    pickFromAction: Action,
    pickTransferStationAction: Action,
    pickToAction: Action,
    refreshAction: Action,
) {
    val secondPalette = direction.secondSystem.palette
    Column(
        modifier = GlanceModifier
            .fillMaxSize()
            .background(widgetBackground)
            .padding(14.dp)
    ) {
        RouteHeader(direction, timetable.dateLabel, reverseAction, setupAction)
        Spacer(GlanceModifier.height(6.dp))
        LegRow(timetable.firstLeg, fromAction = pickFromAction, toAction = null)
        Row(
            modifier = GlanceModifier.fillMaxWidth().height(22.dp).padding(start = 46.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            StationLink("經 ${timetable.transferLabel}", secondPalette, pickTransferStationAction)
            if (timetable.waitLabel != null) {
                Spacer(GlanceModifier.width(8.dp))
                SystemTag(timetable.waitLabel, secondPalette)
            }
        }
        LegRow(timetable.secondLeg, fromAction = null, toAction = pickToAction)
        Spacer(GlanceModifier.defaultWeight())
        Row(
            modifier = GlanceModifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                text = timetable.updatedLabel,
                style = captionStyle(),
                modifier = GlanceModifier.clickable(refreshAction).padding(vertical = 4.dp)
            )
            Spacer(GlanceModifier.defaultWeight())
            if (timetable.totalLabel != null) {
                Text(text = "全程 ", style = captionStyle())
                Text(
                    text = timetable.totalLabel,
                    style = TextStyle(
                        fontSize = 10.sp,
                        fontWeight = FontWeight.Bold,
                        color = primaryText
                    )
                )
            }
        }
    }
}

// 空間不夠時只有車種與車次那一欄會被截斷。
@Composable
private fun LegRow(leg: TransferLegRow, fromAction: Action?, toAction: Action?) {
    val palette = leg.system.palette
    Row(
        modifier = GlanceModifier.fillMaxWidth().height(26.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        SystemTag(leg.system.displayName, palette)
        Spacer(GlanceModifier.width(8.dp))
        if (leg.dep != null) {
            Text(
                text = leg.dep,
                maxLines = 1,
                style = TextStyle(
                    fontSize = 16.sp,
                    fontWeight = FontWeight.Bold,
                    color = primaryText
                ),
                modifier = GlanceModifier.padding(end = 8.dp)
            )
        }
        StationLink(leg.from, palette, fromAction)
        Text(text = " → ", style = stationStyle())
        StationLink(leg.to, palette, toAction)
        Text(
            text = leg.message ?: leg.train.orEmpty(),
            maxLines = 1,
            style = if (leg.message != null) {
                TextStyle(fontSize = 11.sp, color = primaryText)
            } else {
                captionStyle()
            },
            modifier = GlanceModifier.defaultWeight().padding(horizontal = 8.dp)
        )
        if (leg.arr != null) {
            Text(
                text = "到 ${leg.arr}",
                maxLines = 1,
                style = TextStyle(
                    fontSize = 12.sp,
                    fontWeight = FontWeight.Bold,
                    color = primaryText
                )
            )
        }
    }
}

// 可以點的車站加底線並用鐵路系統的顏色；action 是 null 就只是文字。
@Composable
private fun StationLink(text: String, palette: TransferPalette, action: Action?) {
    if (action == null) {
        Text(text = text, maxLines = 1, style = stationStyle())
    } else {
        // 點擊範圍撐滿整列高度；文字加上下內距會超出列高而偏低。
        Box(
            modifier = GlanceModifier.fillMaxHeight().clickable(action),
            contentAlignment = Alignment.Center
        ) {
            Text(
                text = text,
                maxLines = 1,
                style = TextStyle(
                    fontSize = 11.sp,
                    fontWeight = FontWeight.Bold,
                    color = palette.text,
                    textDecoration = TextDecoration.Underline
                )
            )
        }
    }
}

@Composable
private fun stationStyle() =
    TextStyle(fontSize = 11.sp, fontWeight = FontWeight.Medium, color = primaryText)

@Composable
private fun RouteHeader(
    direction: TransferDirection,
    caption: String?,
    reverseAction: Action,
    setupAction: Action? = null,
) {
    Row(
        modifier = GlanceModifier.fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically
    ) {
        TransferBadge(direction)
        Spacer(GlanceModifier.width(6.dp))
        Text(
            text = transferTitle(direction),
            style = TextStyle(
                fontSize = 13.sp,
                fontWeight = FontWeight.Bold,
                color = primaryText
            )
        )
        Spacer(GlanceModifier.width(6.dp))
        Text(text = caption.orEmpty(), style = captionStyle())
        Spacer(GlanceModifier.defaultWeight())
        if (setupAction != null) {
            SetupButton(direction.firstSystem, setupAction)
            Spacer(GlanceModifier.width(6.dp))
        }
        ReverseButton(direction.firstSystem, reverseAction)
    }
}

@Composable
private fun SystemTag(text: String, palette: TransferPalette) {
    Box(
        modifier = GlanceModifier
            .background(palette.soft)
            .cornerRadius(6.dp)
            .padding(horizontal = 7.dp, vertical = 2.dp)
    ) {
        Text(
            text = text,
            maxLines = 1,
            style = TextStyle(fontSize = 10.sp, fontWeight = FontWeight.Bold, color = palette.text)
        )
    }
}

// 排版沿用台鐵與高鐵的 PickerContent：每列 chunkSize 個膠囊。
@Composable
internal fun TransferEndStationPickerContent(
    direction: TransferDirection,
    picker: TransferScreen.EndStationPicker,
    stations: List<PickerStation>,
    selectStationAction: (PickerStation) -> Action,
    dismissAction: Action,
) {
    val palette = picker.system.palette
    Column(
        modifier = GlanceModifier
            .fillMaxSize()
            .background(widgetBackground)
            .padding(10.dp)
    ) {
        PickerHeader(
            direction = direction,
            title = "選擇${if (picker.isFrom) "出發" else "到達"}站",
            subtitle = "${picker.system.displayName} · 點選下方車站",
            dismissAction = dismissAction
        )
        ChipRows(stations, picker.system.chipsPerRow) { station, modifier ->
            StationChip(
                text = station.name,
                isSelected = station.stationId == picker.selectedId,
                palette = palette,
                action = selectStationAction(station),
                modifier = modifier
            )
        }
    }
}

@Composable
internal fun TransferStationPickerContent(
    direction: TransferDirection,
    picker: TransferScreen.TransferStationPicker,
    selectAction: (TransferStation) -> Action,
    retryAction: Action,
    dismissAction: Action,
) {
    val palette = direction.firstSystem.palette
    Column(
        modifier = GlanceModifier
            .fillMaxSize()
            .background(widgetBackground)
            .padding(10.dp)
    ) {
        PickerHeader(direction, "選擇轉乘站", "僅列出可轉乘車站", dismissAction)
        // 一對站名比單一站名長，每列只放 3 個。
        ChipRows(picker.options, chunkSize = 3) { option, modifier ->
            StationChip(
                text = option.label,
                isSelected = option.isSelected,
                palette = palette,
                action = selectAction(option.station),
                modifier = modifier
            )
        }
        if (picker.message != null) {
            Column(
                modifier = GlanceModifier.fillMaxWidth().defaultWeight(),
                verticalAlignment = Alignment.CenterVertically,
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                Text(
                    text = picker.message,
                    style = TextStyle(fontSize = 12.sp, color = secondaryText)
                )
                if (picker.canRetry) {
                    Spacer(GlanceModifier.height(8.dp))
                    StationChip(
                        text = "重試",
                        isSelected = false,
                        palette = palette,
                        action = retryAction,
                        modifier = GlanceModifier.width(72.dp)
                    )
                }
            }
        }
    }
}

@Composable
private fun PickerHeader(
    direction: TransferDirection,
    title: String,
    subtitle: String,
    dismissAction: Action,
) {
    Row(
        modifier = GlanceModifier.fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically
    ) {
        TransferBadge(direction)
        Spacer(GlanceModifier.width(8.dp))
        Column(modifier = GlanceModifier.defaultWeight()) {
            Text(
                text = title,
                style = TextStyle(
                    fontSize = 12.sp,
                    fontWeight = FontWeight.Bold,
                    color = primaryText
                )
            )
            Text(text = subtitle, style = captionStyle())
        }
        Box(
            modifier = GlanceModifier
                .size(24.dp)
                .background(controlBackground)
                .cornerRadius(12.dp)
                .clickable(dismissAction)
                .semantics { contentDescription = "關閉" },
            contentAlignment = Alignment.Center
        ) {
            Text(
                text = "×",
                style = TextStyle(
                    fontSize = 14.sp,
                    fontWeight = FontWeight.Bold,
                    color = secondaryText
                )
            )
        }
    }
}

@Composable
private fun <T> ChipRows(
    items: List<T>,
    chunkSize: Int,
    chip: @Composable (item: T, modifier: GlanceModifier) -> Unit,
) {
    items.chunked(chunkSize).forEach { rowItems ->
        Row(modifier = GlanceModifier.fillMaxWidth().padding(top = 6.dp)) {
            rowItems.forEachIndexed { index, item ->
                if (index > 0) Spacer(GlanceModifier.width(6.dp))
                chip(item, GlanceModifier.defaultWeight())
            }
            // 最後一列補空白格，膠囊才會跟上面同寬。
            repeat(chunkSize - rowItems.size) {
                Spacer(GlanceModifier.width(6.dp))
                Spacer(GlanceModifier.defaultWeight())
            }
        }
    }
}

@Composable
private fun StationChip(
    text: String,
    isSelected: Boolean,
    palette: TransferPalette,
    action: Action,
    modifier: GlanceModifier,
) {
    Box(
        modifier = modifier
            .background(if (isSelected) palette.text else controlBackground)
            .cornerRadius(999.dp)
            .padding(vertical = 5.dp)
            .clickable(action),
        contentAlignment = Alignment.Center
    ) {
        Text(
            text = if (isSelected) "✓ $text" else text,
            maxLines = 1,
            style = TextStyle(
                fontSize = 11.sp,
                fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Medium,
                color = if (isSelected) palette.onText else primaryText
            )
        )
    }
}

@Composable
private fun TransferBadge(direction: TransferDirection) {
    Image(
        provider = ImageProvider(
            when (direction) {
                TransferDirection.TRA_TO_THSR -> R.drawable.widget_icon_transfer_tra_to_thsr
                TransferDirection.THSR_TO_TRA -> R.drawable.widget_icon_transfer_thsr_to_tra
            }
        ),
        contentDescription = null,
        modifier = GlanceModifier.size(22.dp)
    )
}

@Composable
private fun SetupButton(firstSystem: RailwaySystem, action: Action) {
    val palette = firstSystem.palette
    Box(
        modifier = GlanceModifier
            .height(24.dp)
            .background(palette.soft)
            .cornerRadius(12.dp)
            .padding(horizontal = 10.dp)
            .clickable(action),
        contentAlignment = Alignment.Center
    ) {
        Text(
            text = "設定",
            style = TextStyle(fontSize = 11.sp, fontWeight = FontWeight.Bold, color = palette.text)
        )
    }
}

@Composable
private fun ShowTimetableButton(palette: TransferPalette, action: Action) {
    Box(
        modifier = GlanceModifier
            .height(22.dp)
            .background(palette.text)
            .cornerRadius(11.dp)
            .padding(horizontal = 12.dp)
            .clickable(action),
        contentAlignment = Alignment.Center
    ) {
        Text(
            text = "顯示班次",
            style = TextStyle(fontSize = 11.sp, fontWeight = FontWeight.Bold, color = palette.onText)
        )
    }
}

@Composable
private fun ReverseButton(firstSystem: RailwaySystem, action: Action) {
    val palette = firstSystem.palette
    Row(
        modifier = GlanceModifier
            .height(24.dp)
            .background(palette.soft)
            .cornerRadius(12.dp)
            .padding(horizontal = 10.dp)
            .clickable(action),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Image(
            provider = ImageProvider(R.drawable.widget_transfer_arrows),
            contentDescription = null,
            colorFilter = ColorFilter.tint(palette.text),
            modifier = GlanceModifier.size(12.dp)
        )
        Spacer(GlanceModifier.width(4.dp))
        Text(
            text = "反向",
            style = TextStyle(fontSize = 11.sp, fontWeight = FontWeight.Bold, color = palette.text)
        )
    }
}

@Composable
private fun StationRow(
    tag: String,
    system: RailwaySystem,
    label: String,
    value: String?,
    action: Action,
) {
    val palette = system.palette
    Row(
        modifier = GlanceModifier.fillMaxWidth().height(26.dp).clickable(action),
        verticalAlignment = Alignment.CenterVertically
    ) {
        SystemTag(tag, palette)
        Spacer(GlanceModifier.width(8.dp))
        Text(
            text = label,
            style = TextStyle(fontSize = 11.sp, color = secondaryText)
        )
        Spacer(GlanceModifier.defaultWeight())
        // Glance 沒有虛線底線，還沒選的用實線底線表示可以點。
        Text(
            text = value ?: "選擇$label",
            maxLines = 1,
            style = TextStyle(
                fontSize = 12.sp,
                fontWeight = FontWeight.Bold,
                color = if (value != null) primaryText else palette.text,
                textDecoration = if (value != null) TextDecoration.None else TextDecoration.Underline
            )
        )
        Spacer(GlanceModifier.width(8.dp))
        Image(
            provider = ImageProvider(R.drawable.widget_chevron_right),
            contentDescription = null,
            colorFilter = ColorFilter.tint(secondaryText),
            modifier = GlanceModifier.width(7.dp).height(11.dp)
        )
    }
}

@Composable
private fun RowDivider() {
    Spacer(GlanceModifier.fillMaxWidth().height(1.dp).background(controlBackground))
}

@Composable
private fun captionStyle() =
    TextStyle(fontSize = 10.sp, color = secondaryText)
