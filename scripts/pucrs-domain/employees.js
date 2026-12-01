// Funcionários da Escola Politécnica (PUCRS). O serviço employees lê o Mongo.
// Os mesmos ids são employee_id em professors e reported_by/resolved_by em resources.

const employees = db.getSiblingDB("employees");
employees.employees.deleteMany({});

employees.employees.insertMany([
  {
    id: "01111111-1111-4111-8111-111111111101",
    registrationNumber: "100234",
    name: "Ana Beatriz Ferreira",
    salary: 18600,
    hireDate: "2012-03-01",
    position: "Professora Adjunta",
    status: "Active",
    phone: "51991002001",
    email: "ana.ferreira@pucrs.br",
    enabled: true,
    dependents: [
      {
        id: "13111111-1111-4111-8111-111111111101",
        name: "Lucas Ferreira",
        birthDate: "2016-09-14",
        dependencyType: "filho",
        status: "Active",
        enabled: true,
      },
      {
        id: "13111111-1111-4111-8111-111111111102",
        name: "Miguel Ferreira",
        birthDate: "2019-02-03",
        dependencyType: "filho",
        status: "Active",
        enabled: true,
      },
    ],
  },
  {
    id: "01111111-1111-4111-8111-111111111102",
    registrationNumber: "100418",
    name: "Ricardo Alves Menezes",
    salary: 19200,
    hireDate: "2008-08-01",
    position: "Professor Titular",
    status: "Active",
    phone: "51991002002",
    email: "ricardo.menezes@pucrs.br",
    enabled: true,
    dependents: [
      {
        id: "13111111-1111-4111-8111-111111111103",
        name: "Helena Menezes",
        birthDate: "1982-06-21",
        dependencyType: "cônjuge",
        status: "Active",
        enabled: true,
      },
    ],
  },
  {
    id: "01111111-1111-4111-8111-111111111103",
    registrationNumber: "100672",
    name: "Camila Duarte Nunes",
    salary: 16400,
    hireDate: "2016-02-15",
    position: "Professora Adjunta",
    status: "Active",
    phone: "51991002003",
    email: "camila.nunes@pucrs.br",
    enabled: true,
    dependents: [],
  },
  {
    id: "01111111-1111-4111-8111-111111111104",
    registrationNumber: "100905",
    name: "Helena Costa Pires",
    salary: 6800,
    hireDate: "2019-04-08",
    position: "Técnica de Laboratório",
    status: "Active",
    phone: "51991002004",
    email: "helena.pires@pucrs.br",
    enabled: true,
    dependents: [],
  },
  {
    id: "01111111-1111-4111-8111-111111111105",
    registrationNumber: "100988",
    name: "Paulo Henrique Vargas",
    salary: 12000,
    hireDate: "2026-08-03",
    position: "Professor Visitante",
    status: "Active",
    phone: "51991002005",
    email: "paulo.vargas@pucrs.br",
    enabled: true,
    dependents: [],
  },
  {
    id: "01111111-1111-4111-8111-111111111106",
    registrationNumber: "100311",
    name: "Otávio Lima Brandt",
    salary: 21000,
    hireDate: "2004-03-01",
    position: "Coordenador de Ciência da Computação",
    status: "Inactive",
    phone: "51991002006",
    email: "otavio.brandt@pucrs.br",
    enabled: true,
    dependents: [],
  },
]);

const unused = ["classes", "courses", "lessons", "professors", "reservations", "resources", "rooms", "students"];
for (const name of unused) {
  const database = db.getSiblingDB(name);
  for (const collection of database.getCollectionNames()) {
    database.getCollection(collection).deleteMany({});
  }
}

print("employees " + employees.employees.countDocuments());
