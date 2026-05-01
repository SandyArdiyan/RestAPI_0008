import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:restapi/data/models/hewan_model.dart';
import 'package:restapi/logic/bloc/hewan/hewan_bloc.dart';
import 'package:restapi/logic/bloc/hewan/hewan_event.dart';
import 'package:restapi/logic/bloc/hewan/hewan_state.dart';

class EditHewanPage extends StatefulWidget {
  final HewanModel hewan;
  const EditHewanPage({super.key, required this.hewan});

  @override
  State<EditHewanPage> createState() => _EditHewanPageState();
}

class _EditHewanPageState extends State<EditHewanPage> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _namaController;
  late TextEditingController _jenisController;
  late TextEditingController _hargaController;
  late TextEditingController _tanggalLahirController;
  late TextEditingController _statusController;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.hewan.nama);
    _jenisController = TextEditingController(text: widget.hewan.jenis);
    _hargaController = TextEditingController(text: widget.hewan.harga.toString());
    _tanggalLahirController = TextEditingController(text: widget.hewan.tanggalLahir);
    _statusController = TextEditingController(text: widget.hewan.status);
  }

  @override
  void dispose() {
    _namaController.dispose();
    _jenisController.dispose();
    _hargaController.dispose();
    _tanggalLahirController.dispose();
    _statusController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime? initialDate;
    try {
      initialDate = DateTime.parse(_tanggalLahirController.text);
    } catch (e) {
      initialDate = DateTime.now();
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(primary: Color(0xFF1A237E)),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _tanggalLahirController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          "Edit Data Hewan",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: BlocListener<HewanBloc, HewanState>(
        listener: (context, state) {
          if (state is HewanCreatedSuccess) { // Di HewanBloc kamu, Update pake state ini juga
            Navigator.pop(context);
          } else if (state is HewanError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.red),
            );
          }
        },
        child: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1A237E), Color(0xFFAD1457)],
                ),
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(25),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                          width: 1.5,
                        ),
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            _buildGlassTextField(
                              controller: _namaController,
                              hint: "Nama Hewan",
                              icon: Icons.pets,
                              validator: (value) => value!.isEmpty ? 'Tidak boleh kosong' : null,
                            ),
                            const SizedBox(height: 16),
                            _buildGlassTextField(
                              controller: _jenisController,
                              hint: "Jenis Hewan",
                              icon: Icons.category,
                              validator: (value) => value!.isEmpty ? 'Tidak boleh kosong' : null,
                            ),
                            const SizedBox(height: 16),
                            _buildGlassTextField(
                              controller: _hargaController,
                              hint: "Harga",
                              icon: Icons.attach_money,
                              keyboardType: TextInputType.number,
                              validator: (value) => value!.isEmpty ? 'Tidak boleh kosong' : null,
                            ),
                            const SizedBox(height: 16),
                            GestureDetector(
                              onTap: () => _selectDate(context),
                              child: AbsorbPointer(
                                child: _buildGlassTextField(
                                  controller: _tanggalLahirController,
                                  hint: "Tanggal Lahir (YYYY-MM-DD)",
                                  icon: Icons.calendar_today,
                                  validator: (value) => value!.isEmpty ? 'Tidak boleh kosong' : null,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildGlassTextField(
                              controller: _statusController,
                              hint: "Status (ex: Sehat/Sakit)",
                              icon: Icons.health_and_safety,
                              validator: (value) => value!.isEmpty ? 'Tidak boleh kosong' : null,
                            ),
                            const SizedBox(height: 30),
                            BlocBuilder<HewanBloc, HewanState>(
                              builder: (context, state) {
                                if (state is HewanLoading) {
                                  return const CircularProgressIndicator(color: Colors.white);
                                }
                                return SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.blueAccent.shade700,
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                    ),
                                    onPressed: () {
                                      if (_formKey.currentState!.validate()) {
                                        final data = {
                                          "nama": _namaController.text,
                                          "jenis": _jenisController.text,
                                          "harga": int.parse(_hargaController.text),
                                          "tanggal_lahir": _tanggalLahirController.text,
                                          "status": _statusController.text,
                                        };
                                        context.read<HewanBloc>().add(
                                          UpdateHewan(widget.hewan.id, data)
                                        );
                                      }
                                    },
                                    child: const Text(
                                      "Perbarui Data",
                                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(15),
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white60),
          prefixIcon: Icon(icon, color: Colors.white70),
          border: InputBorder.none,
          errorStyle: const TextStyle(color: Colors.yellowAccent, fontWeight: FontWeight.bold),
          contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        ),
      ),
    );
  }
}