class Airline {
  final String name;
  final String logo;

  const Airline(this.name, this.logo);
}

const List<Airline> airlines = [
  Airline('Garuda Indonesia', 'assets/images/logo/garuda_indonesia.png'),
  Airline('Batik Air', 'assets/images/logo/batik_air.png'),
  Airline('Lion Air', 'assets/images/logo/lion_air.png'),
  Airline('AirAsia', 'assets/images/logo/airasia.png'),
  Airline('Citilink', 'assets/images/logo/citilink.png'),
  Airline('Super Air Jet', 'assets/images/logo/super_air_jet.png'),
];

class Airport {
  final String code;
  final String name;
  final String city;

  const Airport(this.code, this.name, this.city);
}

/// Daftar bandara untuk formulir Tambah Penerbangan.
const List<Airport> airports = [
  Airport('SUB', 'Juanda', 'Surabaya'),
  Airport('CGK', 'Soekarno-Hatta', 'Jakarta'),
  Airport('DPS', 'Ngurah Rai', 'Denpasar'),
  Airport('YIA', 'Yogyakarta International', 'Yogyakarta'),
  Airport('BDO', 'Husein Sastranegara', 'Bandung'),
  Airport('SRG', 'Jenderal Ahmad Yani', 'Semarang'),
  Airport('KNO', 'Kualanamu', 'Medan'),
  Airport('UPG', 'Sultan Hasanuddin', 'Makassar'),
  Airport('BPN', 'Sultan Aji Muhammad Sulaiman', 'Balikpapan'),
  Airport('PLM', 'Sultan Mahmud Badaruddin II', 'Palembang'),
  Airport('LOP', 'Lombok International', 'Lombok'),
];