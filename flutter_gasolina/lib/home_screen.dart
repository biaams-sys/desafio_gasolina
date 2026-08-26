import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'abastecimento.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Abastecimento> _abastecimentos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    final prefs = await SharedPreferences.getInstance();
    final String? dataString = prefs.getString('abastecimentos_data');

    if (dataString != null) {
      final List<dynamic> decoded = jsonDecode(dataString);
      setState(() {
        _abastecimentos =
            decoded.map((item) => Abastecimento.fromMap(item)).toList();
        _ordenarLista();
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _ordenarLista() {
    _abastecimentos.sort((a, b) => b.quilometragem.compareTo(a.quilometragem));
  }

  Future<void> _salvarDados() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded =
        jsonEncode(_abastecimentos.map((e) => e.toMap()).toList());
    await prefs.setString('abastecimentos_data', encoded);
  }

  double get _precoMedioPorLitro {
    if (_abastecimentos.isEmpty) return 0;
    final totalValor =
        _abastecimentos.fold(0.0, (sum, item) => sum + item.valorPago);
    final totalLitros =
        _abastecimentos.fold(0.0, (sum, item) => sum + item.litros);
    return totalLitros > 0 ? totalValor / totalLitros : 0;
  }

  double get _consumoMedioGeral {
    if (_abastecimentos.length < 2) return 0;
    
    final listaOrdenadaKm = List<Abastecimento>.from(_abastecimentos)
      ..sort((a, b) => a.quilometragem.compareTo(b.quilometragem));

    double kmTotalPercorrido =
        listaOrdenadaKm.last.quilometragem - listaOrdenadaKm.first.quilometragem;
    
    double litrosConsumidos = 0;
    for (int i = 1; i < listaOrdenadaKm.length; i++) {
      litrosConsumidos += listaOrdenadaKm[i].litros;
    }

    return litrosConsumidos > 0 ? kmTotalPercorrido / litrosConsumidos : 0;
  }

  double? _calcularConsumoItem(int index) {
    if (index >= _abastecimentos.length - 1) return null;

    final atual = _abastecimentos[index];
    final anterior = _abastecimentos[index + 1];

    final deltaKm = atual.quilometragem - anterior.quilometragem;
    if (deltaKm <= 0 || atual.litros <= 0) return null;

    return deltaKm / atual.litros;
  }

  void _adicionarOuEditarAbastecimento({Abastecimento? registroExistente}) {
    _exibirFormularioModal(
      context: context,
      registro: registroExistente,
      onSave: (data, combustivel, litros, valorPago, km) {
        setState(() {
          if (registroExistente == null) {
            _abastecimentos.add(Abastecimento(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              data: data,
              combustivel: combustivel,
              litros: litros,
              valorPago: valorPago,
              quilometragem: km,
            ));
          } else {
            registroExistente.data = data;
            registroExistente.combustivel = combustivel;
            registroExistente.litros = litros;
            registroExistente.valorPago = valorPago;
            registroExistente.quilometragem = km;
          }
          _ordenarLista();
        });
        _salvarDados();
      },
    );
  }

  void _removerAbastecimento(String id) {
    setState(() {
      _abastecimentos.removeWhere((item) => item.id == id);
      _ordenarLista();
    });
    _salvarDados();
  }

  void _exibirFormularioModal({
    required BuildContext context,
    Abastecimento? registro,
    required Function(String data, String combustivel, double litros,
            double valorPago, double km)
        onSave,
  }) {
    final dataCtrl = TextEditingController(
      text: registro?.data ??
          '${DateTime.now().day.toString().padLeft(2, '0')}/${DateTime.now().month.toString().padLeft(2, '0')}/${DateTime.now().year}',
    );
    String combustivelSelecionado = registro?.combustivel ?? 'Gasolina';
    final litrosCtrl =
        TextEditingController(text: registro?.litros.toString() ?? '');
    final valorCtrl =
        TextEditingController(text: registro?.valorPago.toString() ?? '');
    final kmCtrl = TextEditingController(
        text: registro?.quilometragem.toString() ?? '');
    final formKey = GlobalKey<FormState>();

    final opcoesCombustivel = ['Gasolina', 'Etanol', 'Diesel', 'GNV'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                top: 16,
                left: 24,
                right: 24,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 20),
                          decoration: BoxDecoration(
                            color: Colors.grey[400],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      Text(
                        registro == null
                            ? 'Novo Abastecimento'
                            : 'Editar Abastecimento',
                        style: Theme.of(ctx).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: dataCtrl,
                        decoration: InputDecoration(
                          labelText: 'Data',
                          prefixIcon: const Icon(Icons.calendar_today_rounded),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16)),
                          filled: true,
                        ),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Informe a data' : null,
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: combustivelSelecionado,
                        decoration: InputDecoration(
                          labelText: 'Combustível',
                          prefixIcon: const Icon(Icons.local_gas_station_rounded),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16)),
                          filled: true,
                        ),
                        items: opcoesCombustivel.map((op) {
                          return DropdownMenuItem(value: op, child: Text(op));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setModalState(() {
                              combustivelSelecionado = val;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: litrosCtrl,
                              keyboardType: const TextInputType.numberWithOptions(
                                  decimal: true),
                              decoration: InputDecoration(
                                labelText: 'Litros (L)',
                                prefixIcon: const Icon(Icons.opacity_rounded),
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16)),
                                filled: true,
                              ),
                              validator: (v) =>
                                  double.tryParse(v ?? '') == null
                                      ? 'Inválido'
                                      : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: valorCtrl,
                              keyboardType: const TextInputType.numberWithOptions(
                                  decimal: true),
                              decoration: InputDecoration(
                                labelText: 'Valor Pago (R\$)',
                                prefixIcon: const Icon(Icons.attach_money_rounded),
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16)),
                                filled: true,
                              ),
                              validator: (v) =>
                                  double.tryParse(v ?? '') == null
                                      ? 'Inválido'
                                      : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: kmCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Quilometragem Atual (km)',
                          prefixIcon: const Icon(Icons.speed_rounded),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16)),
                          filled: true,
                        ),
                        validator: (v) => double.tryParse(v ?? '') == null
                            ? 'Informe o KM'
                            : null,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: FilledButton(
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              onSave(
                                dataCtrl.text,
                                combustivelSelecionado,
                                double.parse(litrosCtrl.text),
                                double.parse(valorCtrl.text),
                                double.parse(kmCtrl.text),
                              );
                              Navigator.of(ctx).pop();
                            }
                          },
                          style: FilledButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            registro == null
                                ? 'Salvar Abastecimento'
                                : 'Atualizar Abastecimento',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Abastecimentos',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _adicionarOuEditarAbastecimento(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Abastecer'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Preço Médio / L',
                              style: TextStyle(
                                color: colorScheme.onPrimaryContainer
                                    .withAlpha(180),
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'R\$ ${_precoMedioPorLitro.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: colorScheme.onPrimaryContainer,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        height: 40,
                        width: 1,
                        color: colorScheme.onPrimaryContainer.withAlpha(40),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Consumo Médio',
                                style: TextStyle(
                                  color: colorScheme.onPrimaryContainer
                                      .withAlpha(180),
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _consumoMedioGeral > 0
                                    ? '${_consumoMedioGeral.toStringAsFixed(1)} km/L'
                                    : '---',
                                style: TextStyle(
                                  color: colorScheme.onPrimaryContainer,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _abastecimentos.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.local_gas_station_outlined,
                                size: 64,
                                color: colorScheme.outline.withAlpha(120),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Nenhum abastecimento registrado.',
                                style: TextStyle(
                                  color: colorScheme.outline,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                          itemCount: _abastecimentos.length,
                          itemBuilder: (context, index) {
                            final item = _abastecimentos[index];
                            final consumoTrecho = _calcularConsumoItem(index);

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color:
                                      colorScheme.outlineVariant.withAlpha(80),
                                ),
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: () => _adicionarOuEditarAbastecimento(
                                    registroExistente: item),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 20,
                                            backgroundColor:
                                                colorScheme.primaryContainer,
                                            child: Icon(
                                              Icons.local_gas_station_rounded,
                                              color:
                                                  colorScheme.onPrimaryContainer,
                                              size: 22,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  '${item.combustivel} • R\$ ${item.valorPago.toStringAsFixed(2)}',
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 15,
                                                  ),
                                                ),
                                                Text(
                                                  '${item.data} • ${item.quilometragem.toStringAsFixed(0)} km',
                                                  style: TextStyle(
                                                    color: colorScheme
                                                        .onSurfaceVariant,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                                Icons.delete_outline_rounded),
                                            color: colorScheme.error,
                                            onPressed: () =>
                                                _removerAbastecimento(item.id),
                                          ),
                                        ],
                                      ),
                                      const Padding(
                                        padding:
                                            EdgeInsets.symmetric(vertical: 10),
                                        child: Divider(height: 1),
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          _buildInfoChip(
                                            context,
                                            icon: Icons.opacity_rounded,
                                            label:
                                                '${item.litros.toStringAsFixed(1)} L',
                                          ),
                                          _buildInfoChip(
                                            context,
                                            icon: Icons.sell_outlined,
                                            label:
                                                'R\$ ${item.precoPorLitro.toStringAsFixed(2)}/L',
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color:
                                                  colorScheme.tertiaryContainer,
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                            child: Text(
                                              consumoTrecho != null
                                                  ? '${consumoTrecho.toStringAsFixed(1)} km/L'
                                                  : '1º registro',
                                              style: TextStyle(
                                                color: colorScheme
                                                    .onTertiaryContainer,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildInfoChip(BuildContext context,
      {required IconData icon, required String label}) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 16, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}