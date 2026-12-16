import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import '../Rekod_Gaji/rekodAmbilGaji.dart';
import '../Rekod_Gaji/rekodGajiDetail.dart';
import '../Rekod_Gaji/rekodGajiFilter.dart';
import '../resit.dart';
import '../DocumentHelper.dart';
import 'package:notification_center/notification_center.dart';
import '../databaseLocal.dart';
import '../supabaseServer.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:month_year_picker/month_year_picker.dart';

class selectRekodGaji extends StatefulWidget {
  const selectRekodGaji({super.key});

  @override
  State<selectRekodGaji> createState() => _selectRekodGajiState();
}

class _selectRekodGajiState extends State<selectRekodGaji> {
  Icon more_rev_Icon = Icon(Icons.more_vert, color: Colors.white);
  Color colorBorder = Colors.black;
  final myController = TextEditingController();
  String tarikhRekod = "";
  String hariRekod = "";
  DateTime selectedDate = DateTime.now();
  int _removeIndex = -1;
  TextStyle textStyle = TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold);
  bool dark = sharedPreferences?.getBool("darkModeStatus") ?? false;
  Color color = Colors.orange;
  List<DropdownMenuItem> dropDownList = <DropdownMenuItem>[];
  final List<rekodPekerja> _rekodPekerja = <rekodPekerja>[];

  @override
  void initState() {
    if (dark) {
      color = Colors.deepOrange;
      colorBorder = Colors.white;
    }
    NotificationCenter().subscribe('refreshData', _refreshView);
    processServerData(supabaseGaji);
    for (var index = 0; index < rekod_Pekerja.length; index++) {
      rekodPekerja current = rekod_Pekerja.elementAt(index);
      var username = current.username;
      var nama = current.nama;
      if (!current.cucuk && current.slip_gaji) {
        dropDownList.add(
          DropdownMenuItem<String>(
            value: username.isEmpty == true ? null : username,
            child: Text(nama),
          ),
        );
        _rekodPekerja.add(current);
      }
    }
    _rekodPekerja.sort((a, b) => a.username.compareTo(b.username));

    super.initState();
  }

  void _refreshView(bool refresh) {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void dispose() {
    if (!mounted) return;
    // Clean up the controller when the widget is disposed.
    myController.dispose();
    // loadDataServer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Container buildCollectionView;
    buildCollectionView = Container(
      margin: EdgeInsets.only(top: 5),
      child: ListView.builder(
        itemCount: rekod_Gaji.length,
        itemBuilder: (BuildContext context, int index) {
          rekodGaji current = rekod_Gaji.elementAt(index);
          return GestureDetector(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Container(
                  margin: EdgeInsets.only(left: 5),
                  alignment: Alignment.centerLeft,
                  height: 50,
                  color: Colors.transparent,
                  child: Text(
                    '${current.hari}, ${current.tarikh}',
                    style: textStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
                Divider(thickness: 1, height: 10, color: Colors.grey),
              ],
            ),
            onTap: () {
              final List<rekodPekerja> pekerja = <rekodPekerja>[];
              for (var index = 0; index < rekod_Pekerja.length; index++) {
                rekodPekerja current = rekod_Pekerja.elementAt(index);
                if (!current.cucuk) {
                  pekerja.add(current);
                }
              }
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => selectRekodGajiDetail(
                    selectIndex: index,
                  ),
                ),
              );
            },
            onLongPress: () {
              if (!delete) {
                return;
              }
              _removeIndex = index;
              showDialogRequired(
                context,
                "Pengesahan Memadam",
                "Adakah anda ingin memadam data ini",
              );
            },
          );
        },
      ),
    );

    final settingButton = Padding(
      padding: EdgeInsets.only(right: 5.0),
      child: PopupMenuButton(
        icon: write ? more_rev_Icon : null,
        onSelected: (item) {
          // your logic
          if (item == '1') {
            showDialogNamaPekerjaRequired(context, item);
          } else if (item == '2' || item == '3') {
            showDialogNamaPekerjaRequired(context, item);
          } else if (item == '4') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    selectRekodGajiFilter(),
              ),
            );
          } else if (item == '5') {
            showDialogNamaPekerjaRequired(context, item);
          } else if (item == '6') {
            showDialogRequiredRemoveData(context);
          }
        },
        itemBuilder: (BuildContext bc) {
          var menu = const [
            PopupMenuItem(value: '1', child: Text("Ambil Gaji")),
            PopupMenuItem(value: '4', child: Text("Rekod Terperinci")),
          ];
          if (write && delete) {
            menu = const [
              PopupMenuItem(value: '1', child: Text("Ambil Gaji")),
              PopupMenuItem(value: '2', child: Text("Slip Gaji")),
              PopupMenuItem(value: '3', child: Text("Slip Gaji Tanpa KWSP")),
              PopupMenuItem(value: '4', child: Text("Rekod Terperinci")),
              PopupMenuItem(value: '5', child: Text("Cipta Semula Slip Gaji")),
              PopupMenuItem(value: '6', child: Text("Padam Seluruh Data")),
            ];
          }
          return menu;
        },
      ),
    );
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        foregroundColor: Colors.transparent,
        title: Text("Rekod Gaji", style: TextStyle(color: Colors.white)),
        actions: <Widget>[settingButton],
        centerTitle: true,
      ),
      body: SafeArea(
        child: buildCollectionView),
      floatingActionButton: FloatingActionButton(
        backgroundColor: color,
        foregroundColor: Colors.white,
        onPressed: () {
          _selectDate(context) as String;
        },
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }

  void showDialogNamaPekerjaRequired(
      BuildContext context,
      String item,
      ) {
    final parentContext = context;

    final myController = TextEditingController();
    String username = "";

    showDialog(
      context: parentContext,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Sila Pilih Nama Pekerja"),
          content: DropdownButtonFormField(
            isExpanded: true,
            initialValue: null,
            onChanged: (value) {
              username = value ?? "";
            },
            items: dropDownList,
          ),
          actions: [
            TextButton(
              child: const Text('Batal'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            TextButton(
              child: const Text('Simpan'),
              onPressed: () async {
                if (username.isEmpty) return;

                Navigator.of(dialogContext).pop();

                final namaPekerja = username;

                if (item == '1') {
                  Navigator.push(
                    parentContext,
                    MaterialPageRoute(
                      builder: (context) =>
                          selectRekodAmbilGaji(nama: namaPekerja),
                    ),
                  );
                } else if (item == '2' || item == '3') {
                  final pdfFile = await PdfSlipGaji.generate(
                    PdfColors.black,
                    namaPekerja,
                    item == '2',
                  );

                  FileHandleApi.openFile(pdfFile);
                } else if (item == '5') {
                  final result = _rekodPekerja.firstWhere(
                        (e) => e.username == namaPekerja,
                  );

                  final picked = await _selectMonthYear(
                    parentContext,
                  );

                  if (!mounted ||
                      !parentContext.mounted ||
                      picked == null) {
                    return;
                  }

                  final tarikhSlip =
                  DateFormat('MMMM yyyy').format(picked);

                  showDialogTextRequired(
                    parentContext,
                    "Masukkan data ${result.nama}",
                    namaPekerja,
                    tarikhSlip: tarikhSlip,
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  void showDialogTextRequired(
      BuildContext context,
      String title,
      String username, {
        String tarikhSlip = "",
      }) {
    final parentContext = context;
    if (role.toLowerCase() != "admin") {
      return;
    }
    var myController1 = TextEditingController();
    var myController2 = TextEditingController();
    var myController3 = TextEditingController();
    String errorText = "Sila masukkan beberapa jumlah gaji";
    final formKey = GlobalKey<FormState>();
    showDialog(
      context: parentContext,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, dialogSetState) {
            return AlertDialog(
              title: Text(title),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Tarikh :', style: textStyle),

                    TextButton(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          width: 1.0,
                          color: colorBorder,
                        ),
                      ),
                      onPressed: () async {
                        final picked = await _selectMonthYear(
                          parentContext,
                        );

                        if (picked == null ||
                            !parentContext.mounted) {
                          return;
                        }

                        dialogSetState(() {
                          tarikhSlip =
                              DateFormat('MMMM yyyy').format(picked);
                        });
                      },
                      child: Text(tarikhSlip),
                    ),

                    // Kekalkan semua TextFormField anda di sini.
                    Text(
                      'Jumlah Gaji :',
                      style: textStyle,
                      textAlign: TextAlign.left,
                    ),
                    TextFormField(
                      autofocus: true,
                      controller: myController1,
                      decoration: InputDecoration(),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[0-9+\-*/.]'),
                        ),
                      ],
                      textInputAction:
                      TextInputAction.next, // Moves focus to next.
                    ),
                    Text(
                      'KWSP :',
                      style: textStyle,
                      textAlign: TextAlign.left,
                    ),
                    TextFormField(
                      autofocus: true,
                      controller: myController2,
                      decoration: InputDecoration(),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[0-9+\-*/.]'),
                        ),
                      ],
                      textInputAction:
                      TextInputAction.next, // Moves focus to next.
                    ),
                    Text(
                      'KWSP Majikan :',
                      style: textStyle,
                      textAlign: TextAlign.left,
                    ),
                    TextFormField(
                      autofocus: true,
                      controller: myController3,
                      decoration: InputDecoration(),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[0-9+\-*/.]'),
                        ),
                      ],
                      textInputAction:
                      TextInputAction.next, // Moves focus to next.
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  child: const Text('Batal'),
                  onPressed: () async {
                    Navigator.of(context).pop();
                  },
                ),
                TextButton(
                  child: const Text('Simpan'),
                  onPressed: () async {
                    Navigator.of(context).pop();
                    var gaji = 0.0;
                    var KWSP = 0;
                    var Majikan = 0;
                    if (!(myController.text.isEmpty)) {
                      gaji = myController.text.totalDoubleNumber();
                    }
                    if (!(myController1.text.isEmpty)) {
                      gaji = myController1.text.totalDoubleNumber();
                    }
                    if (!(myController2.text.isEmpty)) {
                      KWSP = myController2.text.totalIntNumber();
                    }
                    if (!(myController3.text.isEmpty)) {
                      Majikan = myController3.text.totalIntNumber();
                    }

                    Map<String, dynamic> detailGaji = {};
                    detailGaji = {
                      "Tarikh":tarikhSlip,
                      "Gaji" : gaji,
                      "KWSP" : KWSP,
                      "Majikan" : Majikan
                    };
                    final pdfFile = await PdfSlipGaji.generate(
                        PdfColors.black,
                        username,
                        false, detailGaji: detailGaji
                    );
                    // opening the pdf file
                    FileHandleApi.openFile(pdfFile);

                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<DateTime?> _selectMonthYear(
      BuildContext parentContext,
      ) async {
    final now = DateTime.now();

    final DateTime? picked = await showMonthYearPicker(
      context: parentContext,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year, now.month),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(0.95),
          ),
          child: Transform.scale(
            scale: 0.90,
            child: child!,
          ),
        );
      },
    );

    if (!mounted || !parentContext.mounted || picked == null) {
      return null;
    }

    setState(() {
      selectedDate = picked;
    });

    return picked;
  }

  void showDialogRequired(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              child: const Text('Batal'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Ya'),
              onPressed: () {
                Navigator.of(context).pop();
                if (_removeIndex > -1) {
                  removeItemInServer(_removeIndex);
                }
                _removeIndex = -1;
              },
            ),
          ],
        );
      },
    );
  }

  void _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      initialEntryMode: DatePickerEntryMode.calendar,
      firstDate: DateTime(selectedDate.year - 5),
      lastDate: DateTime(selectedDate.year + 1),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
        hariRekod = DateFormat('EEE').format(selectedDate);
        if (hariRekod.contains("Sun")) {
          hariRekod = "Ahad";
        } else if (hariRekod.contains("Mon")) {
          hariRekod = "Isnin";
        } else if (hariRekod.contains("Tue")) {
          hariRekod = "Selasa";
        } else if (hariRekod.contains("Wed")) {
          hariRekod = "Rabu";
        } else if (hariRekod.contains("Thu")) {
          hariRekod = "Khamis";
        } else if (hariRekod.contains("Fri")) {
          hariRekod = "Jumaat";
        } else if (hariRekod.contains("Sat")) {
          hariRekod = "Sabtu";
        }
        tarikhRekod = DateFormat('dd/MM/yyyy').format(selectedDate);
        DateTime tempDate1 = DateFormat(
          "dd/MM/yyyy",
        ).parse(tarikhRekod.toString());
        var epochTime = tempDate1.millisecondsSinceEpoch.toString();
        if (!rekod_Gaji.map((item) => item.tarikh).contains(tarikhRekod)) {
          insertServer(rekodGaji(epochTime, tarikhRekod, hariRekod));
        }
      });
    }
  }

  Future<void> insertServer(rekodGaji usr) async {
    final result = await insertUpdateTable(supabaseGaji, usr.toMapServer());
    var resultRekod = rekodGaji.fromMap(result);
    _rekodPekerja.sort((a, b) => a.username.compareTo(b.username));
    for (var index = 0; index < _rekodPekerja.length; index++) {
      rekodPekerja current = _rekodPekerja.elementAt(index);
      print("rekod >>> $index >> ${current.username}");
      int idPekerja = current.id;
      num simpan = current.gajiSimpan;
      num harian = current.gajiHarian;
      if (!current.cucuk && current.slip_gaji) {
        rekodGajiDetail rekodDetail = rekodGajiDetail(
          resultRekod.id,
          idPekerja,
          simpan,
          harian,
        );
        insertDetailServer(rekodDetail);
        usr.rekod.insert(usr.rekod.length, rekodDetail);
      }
    }
    addItem(usr);
  }

  Future<void> insertDetailServer(rekodGajiDetail usr) async {
    await insertUpdateTable(supabaseGajiDetail, usr.toMapServer());
  }

  // addItem adds our User Class item to list.
  void addItem(rekodGaji usr) {
    saveData();
    rekod_Gaji.add(usr);
  }

  void removeItemInServer(int index) {
    tarikhRekod = rekod_Gaji[index].tarikh;
    var id = rekod_Gaji[index].id;
    deleteRow(supabaseGaji, id);
    removeItem(index);
  }

  void removeItem(int index) {
    rekod_Gaji.removeAt(index);
    saveData();
  }

  void showDialogRequiredRemoveData(
      BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Pengesahan Memadam"),
          content: Text("Adakah anda ingin memadam semua data ini?"),
          actions: <Widget>[
            TextButton(
              child: const Text('Batal'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Ya'),
              onPressed: () {
                Navigator.of(context).pop();
                removeAll();
              },
            ),
          ],
        );
      },
    );
  }

  void removeAll() {
    deleteAllRecord(supabaseGaji);
    rekod_Gaji.clear();
    for (var index = 0; index < rekod_Pekerja.length; index++) {
      rekodPekerja current = rekod_Pekerja.elementAt(index);
      List<rekodAmbilGaji> rekodAmbil = List<rekodAmbilGaji>.from(
        current.rekodAmbil).toList();
      var target = rekodAmbil.elementAt(
        rekodAmbil.indexWhere((element) => element.pekerjaId == current.id),
      );
      deleteRow(supabaseAmbilGaji,target.id);
    }
    saveData();
  }

  // This block saves our list locally.
  void saveData() {
    saveDataLocal();
  }
}
