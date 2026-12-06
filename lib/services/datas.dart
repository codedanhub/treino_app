// Textos de data em português, sem depender de configuração de idioma.

const _meses = [
  '',
  'janeiro',
  'fevereiro',
  'março',
  'abril',
  'maio',
  'junho',
  'julho',
  'agosto',
  'setembro',
  'outubro',
  'novembro',
  'dezembro',
];

const _diasDaSemana = [
  '',
  'Segunda',
  'Terça',
  'Quarta',
  'Quinta',
  'Sexta',
  'Sábado',
  'Domingo',
];

/// Ex: "Domingo, 6 de dezembro".
String dataPorExtenso(DateTime data) =>
    '${_diasDaSemana[data.weekday]}, ${data.day} de ${_meses[data.month]}';

/// "Bom dia", "Boa tarde" ou "Boa noite", conforme a hora.
String saudacao(DateTime agora) {
  if (agora.hour >= 5 && agora.hour < 12) return 'Bom dia';
  if (agora.hour >= 12 && agora.hour < 18) return 'Boa tarde';
  return 'Boa noite';
}

/// Dia e mês com dois dígitos. Ex: "06/12".
String diaMes(DateTime data) =>
    '${data.day.toString().padLeft(2, '0')}/'
    '${data.month.toString().padLeft(2, '0')}';
