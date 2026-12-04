enum Stato {
  ricevuta(1, 'Ricevuta'),
  accolta(2, 'Accolta'),
  respinta(3, 'Respinta'),
  elaborazione(4, 'Elaborazione'),
  conclusa(5, 'Conclusa');

  final int id;
  final String stato;

  const Stato(this.id, this.stato);

  static Stato fromId(int id) {
    return Stato.values.firstWhere(
      (stato) => stato.id == id,
      orElse: () => Stato.ricevuta,
    );
  }
}

enum Tipologia {
  idraulico(1, "Idraulico"),
  elettrico(2, "Elettrico"),
  fognario(3, "Fognario"),
  gas(4, "Gas"),
  lineeDati(5, "Linee dati");

  final int id;
  final String tipologia;

  const Tipologia(this.id, this.tipologia);

  static Tipologia fromId(int id) {
    return Tipologia.values.firstWhere(
      (tipologia) => tipologia.id == id,
      orElse: () => Tipologia.idraulico,
    );
  }
}

enum Ruolo {
  amministratore(1, "Amministratore"),
  operatore(2, "Operatore"),
  manutentore(3, "Manutentore");

  final int id;
  final String ruolo;

  const Ruolo(this.id, this.ruolo);

  static Ruolo fromId(int id) {
    return Ruolo.values.firstWhere(
      (ruolo) => ruolo.id == id,
      orElse: () => Ruolo.manutentore,
    );
  }
}
