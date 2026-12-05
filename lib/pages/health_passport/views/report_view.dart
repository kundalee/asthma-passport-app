import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import '../../../models/passport_models.dart';
import '../../../theme/app_colors.dart';
import '../../../components/custom_button.dart';
import '../../../components/card_container.dart';
import '../../../components/custom_dialog.dart';
import '../../../services/api_service.dart';

class HealthReportView extends StatefulWidget {
  final PassportInfo info;
  final PassportHistorySummary history;
  final String dateStr;
  final Function(int) onSwitchView;

  const HealthReportView({
    super.key,
    required this.info,
    required this.history,
    required this.dateStr,
    required this.onSwitchView,
  });

  @override
  State<HealthReportView> createState() => _HealthReportViewState();
}

class _HealthReportViewState extends State<HealthReportView> {
  bool isDownloading = false;

  Future<void> _downloadReport() async {
    setState(() => isDownloading = true);
    try {
      final result = await ApiService.downloadPassportFile(widget.dateStr);
      if (!mounted) return;

      if (!result.success || result.data == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.message ?? '無法下載報告')),
        );
        return;
      }

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/action_plan_report_${widget.dateStr.replaceAll('-', '')}.pdf');
      await file.writeAsBytes(result.data!);

      final openResult = await OpenFilex.open(file.path);
      if (!mounted) return;
      if (openResult.type != ResultType.done) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(openResult.message.isNotEmpty ? openResult.message : '無法開啟報告')),
        );
      }
    } finally {
      if (mounted) setState(() => isDownloading = false);
    }
  }

  void _showNewPlanNoticeDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => CustomDialog(
        iconPath: 'assets/icons/alert-info.svg',
        content: '此功能為醫護專用，一般使用者不建議進入！',
        buttonText: '我是醫護人員，繼續使用',
        onButtonPressed: () {
          Navigator.pop(dialogContext);
          widget.onSwitchView(2);
        },
        secondaryButtonText: '返回',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.info.name;
    final age = widget.info.age;
    final statusTitle = widget.history.statusLevel;
    final recordDate = widget.history.recordDate;

    return CardContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Row(
              spacing: 8,
              children: [
                SvgPicture.asset(
                  'assets/icons/document.svg',
                  width: 24,
                  height: 24,
                  colorFilter: const ColorFilter.mode(AppColors.primaryGreen, BlendMode.srcIn),
                ),
                const Text(
                  '近期紀錄簡報',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.mirage, height: 1.5),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  const Text(
                    '基本資料',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black, height: 1.5),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('姓名', style: TextStyle(fontSize: 14, fontWeight: FontWeight.normal, color: Colors.black, height: 1.71)),
                      Text(name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.normal, color: Colors.black, height: 1.71)),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('年齡', style: TextStyle(fontSize: 14, fontWeight: FontWeight.normal, color: Colors.black, height: 1.71)),
                      Text(age == '-' ? age : '$age 歲', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.normal, color: Colors.black, height: 1.71)),
                    ],
                  ),
                ],
              ),
            ),
            _buildStatusCard(statusTitle),
            SizedBox(
              width: double.infinity,
              child: CustomButton(
                text: '填寫新計畫',
                onPressed: _showNewPlanNoticeDialog,
                backgroundColor: AppColors.primaryGreen,
                padding: const EdgeInsets.all(12),
                borderRadius: 4,
                height: 37,
              ),
            ),
            if (recordDate != null) ...[
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  text: '查看計畫',
                  onPressed: () => widget.onSwitchView(3),
                  backgroundColor: AppColors.solidBlue,
                  padding: const EdgeInsets.all(12),
                  borderRadius: 4,
                  height: 37,
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  text: '下載報告',
                  onPressed: _downloadReport,
                  isLoading: isDownloading,
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  border: const BorderSide(color: AppColors.secondaryGrayW, width: 1),
                  padding: const EdgeInsets.all(12),
                  borderRadius: 4,
                  height: 37,
                ),
              ),
              Text(
                '前一次填寫日期：$recordDate',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black, height: 1.71, letterSpacing: 0),
              ),
            ],
          ],
        ),
    );
  }

  Widget _buildStatusCard(String? statusTitle) {
    final hasData = statusTitle != null;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: hasData ? AppColors.honeydew : AppColors.secondaryGray2,
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Column(
        spacing: 8,
        children: [
          const Text(
            '前一個月控制狀況',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.normal, color: Colors.black, height: 1.71),
          ),
          Text(
            hasData ? statusTitle : '無資料',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: hasData ? AppColors.primaryGreen : Colors.black,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}
