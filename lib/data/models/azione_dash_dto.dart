class AzioneDashDto {
  final int id;
  final int idSegnalazione;
  final int idStato;

  final String nomeAzione;
  final String descrizione;
  final String descrizioneSegnalazione;
  final String luogoSegnalazione;

  final DateTime dataAzione;
  final DateTime? dataModifica;
  final DateTime? dataChiusura;

  const AzioneDashDto({
    required this.id,
    required this.idSegnalazione,
    required this.idStato,
    required this.nomeAzione,
    required this.descrizione,
    required this.descrizioneSegnalazione,
    required this.luogoSegnalazione,
    required this.dataAzione,
    this.dataModifica,
    this.dataChiusura,
  });

  factory AzioneDashDto.fromJson(Map<String, dynamic> json) {
    return AzioneDashDto(
      id: json['id'],
      idSegnalazione: json['idSegnalazione'],
      idStato: json['idStato'],
      nomeAzione: json['nomeAzione'],
      descrizione: json['descrizione'],
      descrizioneSegnalazione: json['descrizioneSegnalazione'],
      luogoSegnalazione: json['luogoSegnalazione'],
      dataAzione: DateTime.parse(json['dataAzione']),

      dataModifica: json['dataModifica'] != null
          ? DateTime.parse(json['dataModifica'])
          : null,
      dataChiusura: json["dataChiusura"] != null
          ? DateTime.parse(json['dataChiusura'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'idStato': idStato,
      'idSegnalazione': idSegnalazione,
      'nomeAzione': nomeAzione,
      'descrizione': descrizione,
      'descrizioneSegnalazione': descrizioneSegnalazione,
      'luogoSegnalazione': luogoSegnalazione,
      'dataAzione': dataAzione.toIso8601String().split('T').first,

      'dataModifica': dataModifica?.toIso8601String().split('T').first,
      'dataChiusura': dataChiusura?.toIso8601String().split('T').first,
    };
  }
}
