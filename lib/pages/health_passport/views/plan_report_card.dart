import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../theme/app_colors.dart';
import '../../../components/card_container.dart';

// Usage text for relief meds, which are taken as needed rather than on a
// day/night schedule. Sent as `info` when saving a plan.
const String reliefMedicationInfo = '需要的時候使用';

class PlanMedicationDisplay {
  final String name;
  final String morn;
  final String even;
  final String? info;
  final String? note;

  const PlanMedicationDisplay({
    required this.name,
    required this.morn,
    required this.even,
    this.info,
    this.note,
  });
}

const Map<String, Color> planLevelBackgroundColors = {
  '氣喘完全控制': AppColors.secondaryGreen,
  '氣喘部分控制': AppColors.secondaryYellow,
  '氣喘控制不佳': AppColors.secondaryOrange,
  '氣喘急性發作': AppColors.secondaryRed,
};

const Map<String, Color> planLevelIconColors = {
  '氣喘完全控制': AppColors.primaryGreen,
  '氣喘部分控制': AppColors.primaryYellow,
  '氣喘控制不佳': AppColors.primaryOrange,
  '氣喘急性發作': AppColors.primaryRed,
};

// Border drawn around the selected level in the report.
const Map<String, Color> planLevelBorderColors = {
  '氣喘完全控制': AppColors.primaryGreen,
  '氣喘部分控制': AppColors.primaryYellow,
  '氣喘控制不佳': AppColors.primaryOrangeL,
  '氣喘急性發作': AppColors.primaryRed,
};

// Symptoms that describe each level, in display order.
const Map<String, List<String>> planLevelPoints = {
  '氣喘完全控制': [
    '需要氣喘緩解症狀的藥物每週不超過 2 天。',
    '夜間無氣喘症狀。',
    '白天沒有氣喘症狀。',
    '我能完成我的所有活動。',
  ],
  '氣喘部分控制': [
    '需要氣喘SABA緩解藥物比平常多或每週超過 2 天。',
    '半夜會因氣喘醒來。',
    '白天有氣喘症狀。',
    '因氣喘而使活動受限。',
  ],
  '氣喘控制不佳': [
    '氣喘SABA緩解藥物效果未達3小時。',
    '夜間經常因氣喘症狀醒來。',
    '白天有氣喘症狀。',
    '感覺呼吸困難。',
  ],
  '氣喘急性發作': [
    '氣喘SABA緩解藥物完全無效。',
    '無法說完整一句話。',
    '呼吸極度困難。',
    '感覺氣喘已失控。',
    '嘴唇發紫。',
  ],
};

const Map<String, String> planLevelIconPaths = {
  '氣喘部分控制': 'assets/icons/alert-info.svg',
  '氣喘控制不佳': 'assets/icons/alert-info.svg',
  '氣喘急性發作': 'assets/icons/emergency.svg',
};

// The 緊急措施 steps for an acute attack, shown on the new-plan form and in
// the report when the level is 氣喘急性發作.
class EmergencyInstructions extends StatelessWidget {
  const EmergencyInstructions({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          _buildStep(1, 'assets/icons/emergency.svg', '立即撥打救護車', '電話撥打 119'),
          _buildStep(2, 'assets/icons/healing.svg', '進行氣喘發作緊急處理', '趕快使用氣喘專用藥物'),
        ],
      ),
    );
  }

  Widget _buildStep(int number, String iconPath, String title, String subtitle) {
    return Row(
      spacing: 12,
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: AppColors.primaryRed, borderRadius: BorderRadius.circular(4)),
          child: Text('$number', style: const TextStyle(fontSize: 14, color: Colors.white, height: 1, letterSpacing: 0)),
        ),
        Container(
          width: 48,
          height: 48,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: AppColors.primaryRed, borderRadius: BorderRadius.circular(8)),
          child: SvgPicture.asset(iconPath, width: 32, height: 32, colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn)),
        ),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              // IntrinsicWidth keeps the line as wide as the title.
              IntrinsicWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 2,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: Colors.black, height: 1.6, letterSpacing: 0)),
                    Container(height: 2, color: Colors.black),
                  ],
                ),
              ),
              Text(subtitle, style: const TextStyle(fontSize: 16, color: Colors.black, height: 1.625, letterSpacing: 0)),
            ],
          ),
        ),
      ],
    );
  }
}

// The 行動計畫指派報告 card shared by NewPlanView's in-progress-form preview
// and PassportPlanView's read-only view of a saved plan — same layout,
// different data sources.
class PlanReportCard extends StatelessWidget {
  final String patientName;
  final String recordDate;
  final String? statusLevel;
  final List<PlanMedicationDisplay> controlMeds;
  final List<PlanMedicationDisplay> reliefMeds;
  final String? notes;
  final String? doctorName;

  const PlanReportCard({
    super.key,
    required this.patientName,
    required this.recordDate,
    required this.statusLevel,
    required this.controlMeds,
    required this.reliefMeds,
    required this.notes,
    required this.doctorName,
  });

  @override
  Widget build(BuildContext context) {
    final isAcute = statusLevel == '氣喘急性發作';

    return CardContainer(
      padding: const EdgeInsets.only(left: 11, top: 16, right: 16, bottom: 24),
      borderRadius: 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          const SizedBox(
            width: double.infinity,
            child: Text(
              '行動計畫指派報告',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.black, height: 1.0, letterSpacing: 0),
            ),
          ),
          const Divider(height: 4, thickness: 4, color: Colors.black),
          Container(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                const Text('基本資料', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black, height: 1.5, letterSpacing: 0)),
                _buildRow('病患姓名', patientName),
                _buildRow('填寫日期', recordDate),
              ],
            ),
          ),
          const Divider(height: 4, thickness: 4, color: AppColors.sweetGrey),
          Container(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                const Text('氣喘控制狀況', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black, height: 1.5, letterSpacing: 0)),
                for (final level in planLevelPoints.keys) _buildLevelCard(level, selected: level == statusLevel),
              ],
            ),
          ),
          const Divider(height: 4, thickness: 4, color: AppColors.sweetGrey),
          if (isAcute)
            const EmergencyInstructions()
          else ...[
            _buildMedicationList('控制藥物', controlMeds),
            _buildMedicationList('緩解藥物', reliefMeds, asNeeded: true),
          ],
          const Divider(height: 4, thickness: 4, color: AppColors.sweetGrey),
          Container(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                const Text('備註事項', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black, height: 1.5, letterSpacing: 0)),
                Text(
                  notes?.isNotEmpty == true ? notes! : '無',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black, height: 1.71, letterSpacing: 0),
                ),
              ],
            ),
          ),
          const Divider(height: 4, thickness: 4, color: Colors.black),
          Container(
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: 8,
              children: [
                const Text('醫師確認：', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black, height: 1.71, letterSpacing: 0)),
                Text(
                  doctorName?.isNotEmpty == true ? doctorName! : '未確認',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                    height: 1,
                    letterSpacing: 0,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Every level is listed; the chosen one gets a border in its accent color.
  Widget _buildLevelCard(String level, {required bool selected}) {
    final iconColor = planLevelIconColors[level] ?? AppColors.primaryGreen;
    const textStyle = TextStyle(fontSize: 14, fontWeight: FontWeight.normal, color: Colors.black, height: 1.71, letterSpacing: 0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: planLevelBackgroundColors[level],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: selected ? planLevelBorderColors[level] ?? iconColor : Colors.transparent, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Row(
            spacing: 8,
            children: [
              SvgPicture.asset(
                planLevelIconPaths[level] ?? 'assets/icons/check.svg',
                width: 24,
                height: 24,
                colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
              ),
              Text(level, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: iconColor, height: 1.5, letterSpacing: 0)),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              for (final point in planLevelPoints[level]!)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: textStyle),
                    Expanded(child: Text(point, style: textStyle)),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMedicationList(String title, List<PlanMedicationDisplay> medications, {bool asNeeded = false}) {
    return Container(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black, height: 1.5, letterSpacing: 0)),
          if (medications.isEmpty)
            _buildMedicationEntry(const PlanMedicationDisplay(name: '', morn: '', even: ''), 0)
          else
            for (int i = 0; i < medications.length; i++) _buildMedicationEntry(medications[i], i, asNeeded: asNeeded),
        ],
      ),
    );
  }

  Widget _buildMedicationEntry(PlanMedicationDisplay medication, int index, {bool asNeeded = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text('藥物 ${index + 1}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black, height: 1.625, letterSpacing: 0)),
        _buildRow('藥物名稱', medication.name.isNotEmpty ? medication.name : '未指派'),
        if (medication.name.isNotEmpty && asNeeded)
          Text('＊${medication.info?.isNotEmpty == true ? medication.info : reliefMedicationInfo}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black, height: 1.71, letterSpacing: 0))
        else if (medication.name.isNotEmpty) ...[
          _buildRow('- 使用劑量：白天', medication.morn.isNotEmpty ? medication.morn : '未指派'),
          _buildRow('- 使用劑量：夜晚', medication.even.isNotEmpty ? medication.even : '未指派'),
        ],
        if (medication.note?.isNotEmpty == true)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              const Text('備註', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black, height: 1.71, letterSpacing: 0)),
              Text(medication.note!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black, height: 1.71, letterSpacing: 0)),
            ],
          ),
      ],
    );
  }

  Widget _buildRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black, height: 1.71, letterSpacing: 0)),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black, height: 1.71, letterSpacing: 0)),
      ],
    );
  }
}
