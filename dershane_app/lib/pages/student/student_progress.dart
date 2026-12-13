import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../api/api_service.dart';

class StudentProgressPage extends StatefulWidget {
  final String email;
  final bool onlyView;

  const StudentProgressPage({
    super.key,
    required this.email,
    this.onlyView = false,
  });

  @override
  State<StudentProgressPage> createState() => _StudentProgressPageState();
}

class _StudentProgressPageState extends State<StudentProgressPage> {
  List<dynamic> progressList = [];
  bool loading = true;

  final TextEditingController soruCtrl = TextEditingController();
  final TextEditingController dogruCtrl = TextEditingController();
  final TextEditingController yanlisCtrl = TextEditingController();
  final TextEditingController bosCtrl = TextEditingController();
  final TextEditingController konuCtrl = TextEditingController();

  int soru = 0, dogru = 0, yanlis = 0, bos = 0;

  List<bool> expanded = [];

  @override
  void initState() {
    super.initState();
    loadProgress();
  }

  int _toInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString()) ?? 0;
  }

  Future<void> loadProgress() async {
    final result = await ApiService.getStudentProgress(widget.email);

    if (!mounted) return;

    setState(() {
      if (result != null && result["status"] == "ok") {
        progressList = result["data"] as List<dynamic>;
      } else {
        progressList = [];
      }

      loading = false;
      expanded = List.generate(progressList.length, (_) => false);
    });
  }

  void updatePreview() {
    setState(() {
      soru = int.tryParse(soruCtrl.text) ?? 0;
      dogru = int.tryParse(dogruCtrl.text) ?? 0;
      yanlis = int.tryParse(yanlisCtrl.text) ?? 0;
      bos = int.tryParse(bosCtrl.text) ?? 0;
    });
  }

  Future<void> saveProgress() async {
    if (konuCtrl.text.isEmpty || soru <= 0) return;

    final ok = await ApiService.addStudentProgress(
      email: widget.email,
      konu: konuCtrl.text,
      testAdi: konuCtrl.text,
      soruSayisi: soru,
      dogru: dogru,
      yanlis: yanlis,
      bos: bos,
    );

    if (ok) {
      konuCtrl.clear();
      soruCtrl.clear();
      dogruCtrl.clear();
      yanlisCtrl.clear();
      bosCtrl.clear();
      updatePreview();
      await loadProgress();
    }
  }

  Widget buildPieChart(int dogru, int yanlis, int bos, int toplam) {
    final used = dogru + yanlis + bos;
    final eksik = (toplam - used).clamp(0, toplam);

    final sections = <PieChartSectionData>[];

    if (dogru > 0) {
      sections.add(PieChartSectionData(
        color: Colors.green,
        value: dogru.toDouble(),
        title: "",
      ));
    }
    if (yanlis > 0) {
      sections.add(PieChartSectionData(
        color: Colors.red,
        value: yanlis.toDouble(),
        title: "",
      ));
    }
    if (bos > 0) {
      sections.add(PieChartSectionData(
        color: Colors.orange,
        value: bos.toDouble(),
        title: "",
      ));
    }
    if (eksik > 0) {
      sections.add(PieChartSectionData(
        color: Colors.grey.shade400,
        value: eksik.toDouble(),
        title: "",
      ));
    }

    return SizedBox(
      height: 200,
      child: PieChart(
        PieChartData(
          sectionsSpace: 2,
          centerSpaceRadius: 40,
          sections: sections,
        ),
      ),
    );
  }

  /// 🔥 SADECE KAYITLAR İÇİN: RENK + SAYI
  Widget buildLegendWithValues(
      int dogru, int yanlis, int bos, int toplam) {
    final eksik = (toplam - (dogru + yanlis + bos)).clamp(0, toplam);

    Widget item(Color c, String t, int v) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: c, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            "$t: $v",
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(
        spacing: 16,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          item(Colors.green, "Doğru", dogru),
          item(Colors.red, "Yanlış", yanlis),
          item(Colors.orange, "Boş", bos),
          item(Colors.grey, "Eksik", eksik),
        ],
      ),
    );
  }

  Widget buildLegend() {
    Widget item(Color c, String t) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: c, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(t,
              style: const TextStyle(color: Colors.white70, fontSize: 13)),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          item(Colors.green, "Doğru"),
          item(Colors.red, "Yanlış"),
          item(Colors.orange, "Boş"),
          item(Colors.grey, "Eksik"),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF002366),
      appBar: AppBar(
        backgroundColor: const Color(0xFF002366),
        title:
            const Text("Gelişim Analizi", style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.white),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!widget.onlyView) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          TextField(
                            controller: konuCtrl,
                            style: const TextStyle(color: Colors.white),
                            decoration: input("Konu Adı"),
                            onChanged: (_) => updatePreview(),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: soruCtrl,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(color: Colors.white),
                            decoration: input("Toplam Soru"),
                            onChanged: (_) => updatePreview(),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: dogruCtrl,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(color: Colors.white),
                            decoration: input("Doğru Sayısı"),
                            onChanged: (_) => updatePreview(),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: yanlisCtrl,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(color: Colors.white),
                            decoration: input("Yanlış Sayısı"),
                            onChanged: (_) => updatePreview(),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: bosCtrl,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(color: Colors.white),
                            decoration: input("Boş Sayısı"),
                            onChanged: (_) => updatePreview(),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: saveProgress,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF002366),
                              minimumSize:
                                  const Size(double.infinity, 44),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            child: const Text("Kaydet",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold)),
                          ),
                          if (soru > 0) ...[
                            const SizedBox(height: 20),
                            buildPieChart(dogru, yanlis, bos, soru),
                            buildLegend(),
                          ]
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  const Text("Kayıtlar",
                      style: TextStyle(color: Colors.white, fontSize: 20)),
                  const SizedBox(height: 10),

                  Column(
                    children: List.generate(progressList.length, (i) {
                      final item = progressList[i];
                      final d = _toInt(item["dogru_sayisi"]);
                      final y = _toInt(item["yanlis_sayisi"]);
                      final b = _toInt(item["bos_sayisi"]);
                      final t = _toInt(item["soru_sayisi"]);

                      return GestureDetector(
                        onTap: () =>
                            setState(() => expanded[i] = !expanded[i]),
                        child: Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 16),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item["konu"] ?? "",
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          item["tarih"] ?? "",
                                          style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 13),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    expanded[i]
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    color: Colors.white70,
                                    size: 26,
                                  ),
                                ],
                              ),
                              if (expanded[i]) ...[
                                const SizedBox(height: 14),
                                buildPieChart(d, y, b, t),
                                buildLegendWithValues(d, y, b, t),
                              ]
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
    );
  }

  InputDecoration input(String text) {
    return InputDecoration(
      labelText: text,
      labelStyle: const TextStyle(color: Colors.white70),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.white54),
        borderRadius: BorderRadius.circular(12),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.white),
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  @override
  void dispose() {
    soruCtrl.dispose();
    dogruCtrl.dispose();
    yanlisCtrl.dispose();
    bosCtrl.dispose();
    konuCtrl.dispose();
    super.dispose();
  }
}
