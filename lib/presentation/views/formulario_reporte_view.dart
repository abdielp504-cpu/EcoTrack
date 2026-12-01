import 'package:ecotrack_rutasegura/domain/entities/reporte.dart';
import 'package:ecotrack_rutasegura/presentation/controllers/reporte_controller.dart';
import 'package:flutter/material.dart';

class FormularioReporteView extends StatefulWidget {
  const FormularioReporteView({super.key, required this.controller});

  final ReporteController controller;

  @override
  State<FormularioReporteView> createState() => _FormularioReporteViewState();
}

class _FormularioReporteViewState extends State<FormularioReporteView> {
  static final RegExp _formatoCodigo = RegExp(r'^[A-Z]{3}-[0-9]{4}$');

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _codigoController = TextEditingController();
  final TextEditingController _tituloController = TextEditingController();
  final TextEditingController _descripcionController = TextEditingController();

  String? _categoria;
  int? _prioridad;
  bool _aceptaTerminos = false;
  bool _formularioValido = false;
  bool _enviando = false;
  String? _mensajeError;

  @override
  void dispose() {
    _codigoController.dispose();
    _tituloController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  void _actualizarValidez() {
    final esValido = _formKey.currentState?.validate() ?? false;
    if (esValido != _formularioValido) {
      setState(() => _formularioValido = esValido);
    }
  }

  Future<void> _enviar() async {
    if (!_aceptaTerminos ||
        !_formularioValido ||
        !(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _enviando = true;
      _mensajeError = null;
    });

    try {
      await widget.controller.agregar(
        Reporte(
          codigo: _codigoController.text.trim(),
          titulo: _tituloController.text.trim(),
          descripcion: _descripcionController.text.trim(),
          categoria: _categoria!,
          prioridad: _prioridad!,
          fecha: DateTime.now(),
          sincronizado: false,
        ),
      );

      final errorController = widget.controller.mensajeError;
      if (errorController != null) {
        throw StateError(errorController);
      }

      if (!mounted) return;

      _formKey.currentState?.reset();
      _codigoController.clear();
      _tituloController.clear();
      _descripcionController.clear();
      setState(() {
        _categoria = null;
        _prioridad = null;
        _aceptaTerminos = false;
        _formularioValido = false;
      });
    } catch (error) {
      if (mounted) {
        setState(() => _mensajeError = 'No se pudo completar el envío: $error');
      }
    } finally {
      if (mounted) {
        setState(() => _enviando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final habilitado = _aceptaTerminos && _formularioValido && !_enviando;

    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo reporte')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          onChanged: _actualizarValidez,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                key: const Key('campo_codigo'),
                controller: _codigoController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Código',
                  hintText: 'ABC-1234',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final codigo = value?.trim() ?? '';
                  if (!_formatoCodigo.hasMatch(codigo)) {
                    return 'Formato inválido (ej. ABC-1234)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('campo_titulo'),
                controller: _tituloController,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Escribe un título.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('campo_descripcion'),
                controller: _descripcionController,
                minLines: 3,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Escribe una descripción.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                key: const Key('campo_categoria'),
                initialValue: _categoria,
                decoration: const InputDecoration(
                  labelText: 'Categoría',
                  border: OutlineInputBorder(),
                ),
                items: Reporte.categorias
                    .map(
                      (categoria) => DropdownMenuItem<String>(
                        value: categoria,
                        child: Text(categoria),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _categoria = value),
                validator: (value) {
                  if (value == null) return 'Selecciona una categoría.';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                key: const Key('campo_prioridad'),
                initialValue: _prioridad,
                decoration: const InputDecoration(
                  labelText: 'Prioridad',
                  border: OutlineInputBorder(),
                ),
                items: List<DropdownMenuItem<int>>.generate(
                  3,
                  (index) => DropdownMenuItem<int>(
                    value: index + 1,
                    child: Text('${index + 1}'),
                  ),
                ),
                onChanged: (value) => setState(() => _prioridad = value),
                validator: (value) {
                  if (value == null) return 'Selecciona una prioridad.';
                  return null;
                },
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                key: const Key('chk_terminos'),
                contentPadding: EdgeInsets.zero,
                title: const Text('Acepto los términos de seguridad'),
                value: _aceptaTerminos,
                onChanged: (value) {
                  setState(() => _aceptaTerminos = value ?? false);
                },
                controlAffinity: ListTileControlAffinity.leading,
              ),
              if (_mensajeError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _mensajeError!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('btn_enviar'),
                onPressed: habilitado ? _enviar : null,
                child: Text(_enviando ? 'Enviando...' : 'Enviar reporte'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
