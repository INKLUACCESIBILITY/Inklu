const test = require('node:test');
const assert = require('node:assert/strict');
const {
  normalizeText,
  keywordCounts,
  recommendJobsForUser
} = require('./recommendations');

function job(data) {
  return {
    ...data,
    toObject() {
      return { ...data };
    }
  };
}

const candidate = {
  profile: {
    education: 'Ingeniería de software',
    experience: 1,
    skills: ['JavaScript', 'SQL'],
    location: 'Lima',
    modality: 'Remoto'
  },
  cvAnalysis: {
    skills: ['JavaScript'],
    keywords: [
      { term: 'javascript', count: 3 },
      { term: 'sql', count: 2 },
      { term: 'software', count: 1 }
    ]
  }
};

test('normaliza acentos y mayúsculas para comparar términos', () => {
  assert.equal(normalizeText('INGENIERÍA DE Software'), 'ingenieria de software');
});

test('descarta tokens numéricos al extraer palabras clave', () => {
  const terms = keywordCounts('12345 javascript 6789', 20).map(item => item.term);
  assert.deepEqual(terms, ['javascript']);
});

test('prioriza ofertas relacionadas y explica coincidencias de habilidades', () => {
  const relevant = job({
    _id: 'job-tech',
    title: 'Desarrollador JavaScript',
    description: 'Construir aplicaciones web y consultar bases SQL.',
    category: 'Tecnología',
    modality: 'Remoto',
    location: 'Lima',
    requiredSkills: ['JavaScript', 'SQL'],
    preferredSkills: ['Git'],
    experienceRequired: 1,
    companyId: { name: 'Empresa tecnológica' }
  });
  const unrelated = job({
    _id: 'job-health',
    title: 'Enfermero clínico',
    description: 'Atención de pacientes y coordinación hospitalaria.',
    category: 'Salud',
    modality: 'Presencial',
    location: 'Cusco',
    requiredSkills: ['Enfermería'],
    preferredSkills: [],
    experienceRequired: 3,
    companyId: { name: 'Clínica' }
  });

  const results = recommendJobsForUser(candidate, [unrelated, relevant]);
  assert.equal(results.length, 1);
  assert.equal(results[0]._id, 'job-tech');
  assert.ok(results[0].matchScore >= 0 && results[0].matchScore <= 100);
  assert.ok(results[0].matchReasons.some(reason => reason.includes('Habilidades')));
  assert.ok(results[0].matchedSkills.includes('JavaScript'));
});

test('usa resumen, proyectos y certificaciones cuando el CV no aporta palabras clave', () => {
  const profileOnlyCandidate = {
    profile: {
      education: '',
      professionalSummary: 'Analítica de datos y reportes financieros con Power BI',
      experience: 0,
      skills: [],
      projects: ['Dashboard financiero con reportes automatizados'],
      certifications: ['Fundamentos de análisis de datos'],
      location: '',
      modality: ''
    },
    cvAnalysis: { skills: [], keywords: [] }
  };
  const relevant = job({
    _id: 'job-finance-data',
    title: 'Asistente de reportes financieros',
    description: 'Preparar dashboard y reportes de finanzas usando Power BI.',
    category: 'Finanzas',
    modality: 'Remoto',
    location: 'Lima',
    requiredSkills: ['Power BI'],
    preferredSkills: ['Excel'],
    experienceRequired: 0
  });

  const results = recommendJobsForUser(profileOnlyCandidate, [relevant]);

  assert.equal(results.length, 1);
  assert.equal(results[0]._id, 'job-finance-data');
  assert.ok(results[0].matchScore > 0);
  assert.ok(results[0].careerMatch);
  assert.ok(results[0].matchReasons.some(reason => reason.includes('Coincidencias con tu CV')));
});

test('muestra requisitos obligatorios no encontrados en el perfil sin afirmar que la persona no los tiene', () => {
  const partialCandidate = {
    profile: {
      education: 'Ingeniería de software',
      experience: 1,
      skills: ['Python'],
      projects: [],
      certifications: [],
      location: '',
      modality: ''
    },
    cvAnalysis: {
      skills: ['Python'],
      keywords: [{ term: 'python', count: 3 }, { term: 'software', count: 2 }]
    }
  };
  const opening = job({
    _id: 'python-docker',
    title: 'Desarrollador Python',
    description: 'Desarrollo de software y servicios API.',
    category: 'Tecnología',
    requiredSkills: ['Python', 'Docker'],
    preferredSkills: [],
    experienceRequired: 1
  });

  const [result] = recommendJobsForUser(partialCandidate, [opening]);

  assert.ok(result);
  assert.deepEqual(result.matchedRequiredSkills, ['Python']);
  assert.deepEqual(result.missingRequiredSkills, ['Docker']);
  assert.ok(result.matchReasons.some(reason => reason.includes('No encontramos en tu perfil estos requisitos')));
});

test('excluye ofertas que requieren más experiencia que la declarada por el candidato', () => {
  const demandingJob = job({
    _id: 'job-senior',
    title: 'Desarrollador senior JavaScript',
    description: 'Software y SQL.',
    category: 'Tecnología',
    modality: 'Remoto',
    location: 'Lima',
    requiredSkills: ['JavaScript', 'SQL'],
    preferredSkills: [],
    experienceRequired: 5,
    companyId: { name: 'Empresa' }
  });
  const newCandidate = {
    ...candidate,
    profile: { ...candidate.profile, experience: 0 }
  };
  assert.deepEqual(recommendJobsForUser(newCandidate, [demandingJob]), []);
});

test('excluye ofertas de salud para candidatos de sistemas aunque compartan palabras genéricas', () => {
  const medicalTechnologist = job({
    _id: 'job-medical-technologist',
    title: 'Tecnólogo médico',
    description: 'Gestionar registros, reportes y sistemas de citas; se valoran Excel y organización.',
    category: 'Salud',
    modality: 'Presencial',
    location: 'Lima',
    requiredSkills: ['Excel', 'Organización'],
    preferredSkills: [],
    experienceRequired: 0
  });

  const results = recommendJobsForUser(candidate, [medicalTechnologist]);
  assert.deepEqual(results, []);
});

test('usa carrera y habilidades del perfil aunque el CV aún no haya sido analizado', () => {
  const profileOnlyCandidate = {
    role: 'candidate',
    profile: {
      education: 'Ingeniería de Sistemas',
      experience: 0,
      skills: ['Python', 'SQL'],
      location: 'Lima',
      modality: 'Remoto'
    },
    cvAnalysis: { skills: [], keywords: [] }
  };
  const tech = job({
    _id: 'job-systems',
    title: 'Asistente de sistemas',
    description: 'Soporte de software, consultas SQL y automatización con Python.',
    category: 'Tecnología',
    requiredSkills: ['Python'],
    preferredSkills: ['SQL'],
    experienceRequired: 0
  });
  const medical = job({
    _id: 'job-medical',
    title: 'Tecnólogo médico',
    description: 'Atención clínica y procesamiento de muestras de laboratorio.',
    category: 'Salud',
    requiredSkills: ['Laboratorio clínico'],
    preferredSkills: [],
    experienceRequired: 0
  });

  const results = recommendJobsForUser(profileOnlyCandidate, [medical, tech]);
  assert.deepEqual(results.map(item => item._id), ['job-systems']);
});

test('permite recomendar ofertas de varias áreas profesionales seleccionadas', () => {
  const multiAreaCandidate = {
    profile: {
      education: 'Administración',
      professionalAreas: ['Administración', 'Ingeniería Civil'],
      experience: 0,
      skills: [],
      location: '',
      modality: ''
    },
    cvAnalysis: { skills: [], keywords: [] }
  };
  const adminJob = job({
    _id: 'job-admin',
    title: 'Asistente administrativo',
    description: 'Apoyo en gestión documental y coordinación.',
    category: 'Administración',
    requiredSkills: [],
    preferredSkills: [],
    experienceRequired: 0
  });
  const civilJob = job({
    _id: 'job-civil',
    title: 'Asistente de ingeniería civil',
    description: 'Apoyo en obras civiles, estructuras y planos BIM.',
    category: 'Otro',
    requiredSkills: [],
    preferredSkills: [],
    experienceRequired: 0
  });
  const unrelatedJob = job({
    _id: 'job-health-multi',
    title: 'Enfermero clínico',
    description: 'Atención de pacientes en clínica.',
    category: 'Salud',
    requiredSkills: [],
    preferredSkills: [],
    experienceRequired: 0
  });

  const results = recommendJobsForUser(multiAreaCandidate, [adminJob, civilJob, unrelatedJob]);
  assert.deepEqual(results.map(item => item._id).sort(), ['job-admin', 'job-civil']);
  assert.equal(results.find(item => item._id === 'job-civil').professionalArea, 'Ingeniería Civil');
});

test('reconoce especialidades de ingeniería industrial y telecomunicaciones', () => {
  const engineeringCandidate = {
    profile: {
      education: 'Ingeniería Industrial',
      experience: 0,
      skills: ['Lean manufacturing'],
      location: '',
      modality: ''
    },
    cvAnalysis: { skills: [], keywords: [] }
  };
  const industrialJob = job({
    _id: 'job-industrial',
    title: 'Analista de procesos industriales',
    description: 'Mejora continua y operaciones industriales.',
    category: 'Otro',
    requiredSkills: [],
    preferredSkills: [],
    experienceRequired: 0
  });
  const telecomJob = job({
    _id: 'job-telecom',
    title: 'Ingeniero de telecomunicaciones',
    description: 'Redes de telecomunicaciones y fibra óptica.',
    category: 'Otro',
    requiredSkills: [],
    preferredSkills: [],
    experienceRequired: 0
  });

  const results = recommendJobsForUser(engineeringCandidate, [industrialJob, telecomJob]);
  assert.deepEqual(results.map(item => item._id), ['job-industrial']);
});


test('recomienda ofertas jurídicas a perfiles de Derecho', () => {
  const lawCandidate = {
    profile: {
      education: 'Derecho',
      professionalAreas: ['Derecho'],
      professionalSummary: 'Formación en legislación, contratos y asesoría legal.',
      experience: 0, skills: [], projects: [], certifications: [],
      location: '', modality: ''
    },
    cvAnalysis: { skills: [], keywords: [] }
  };
  const legalJob = job({
    _id: 'job-legal',
    title: 'Asistente legal',
    description: 'Apoyo en revisión de contratos, legislación y documentación jurídica.',
    category: 'Derecho',
    requiredSkills: [], preferredSkills: [], experienceRequired: 0
  });
  const unrelatedJob = job({
    _id: 'job-nursing-law',
    title: 'Técnico de enfermería',
    description: 'Atención de pacientes y cuidados clínicos.',
    category: 'Salud',
    requiredSkills: [], preferredSkills: [], experienceRequired: 0
  });

  const results = recommendJobsForUser(lawCandidate, [unrelatedJob, legalJob]);
  assert.deepEqual(results.map(item => item._id), ['job-legal']);
  assert.equal(results[0].professionalArea, 'Derecho y ciencias jurídicas');
});

test('recomienda ofertas de psicología sin mezclarlas con otras profesiones', () => {
  const psychologyCandidate = {
    profile: {
      education: 'Psicología',
      professionalAreas: ['Psicología'],
      professionalSummary: 'Evaluación psicológica, entrevistas y salud mental.',
      experience: 0, skills: [], projects: [], certifications: [],
      location: '', modality: ''
    },
    cvAnalysis: { skills: [], keywords: [] }
  };
  const psychologyJob = job({
    _id: 'job-psychology',
    title: 'Asistente de psicología',
    description: 'Apoyo en evaluación psicológica, entrevistas y bienestar emocional.',
    category: 'Psicología',
    requiredSkills: [], preferredSkills: [], experienceRequired: 0
  });

  const results = recommendJobsForUser(psychologyCandidate, [psychologyJob]);
  assert.deepEqual(results.map(item => item._id), ['job-psychology']);
});

test('permite afinidad por palabras del perfil para carreras nuevas aún no clasificadas', () => {
  const customCandidate = {
    profile: {
      education: 'Gestión cultural',
      professionalAreas: ['Gestión cultural'],
      professionalSummary: 'Organización de proyectos culturales, patrimonio y producción de eventos.',
      experience: 0, skills: [], projects: [], certifications: [],
      location: '', modality: ''
    },
    cvAnalysis: { skills: [], keywords: [] }
  };
  const culturalJob = job({
    _id: 'job-cultural',
    title: 'Asistente de gestión cultural',
    description: 'Coordinación de proyectos culturales, patrimonio y eventos.',
    category: 'Cultura',
    requiredSkills: [], preferredSkills: [], experienceRequired: 0
  });

  const results = recommendJobsForUser(customCandidate, [culturalJob]);
  assert.deepEqual(results.map(item => item._id), ['job-cultural']);
});


test('admite carreras nuevas añadidas libremente aunque no existan grupos predefinidos', () => {
  const candidateWithNewMajor = {
    profile: {
      education: 'Ingeniería de Robótica',
      professionalAreas: ['Ingeniería de Robótica'],
      professionalSummary: 'Diseño de robots, sistemas autónomos y control de movimiento.',
      experience: 0, skills: [], projects: [], certifications: [], location: '', modality: ''
    },
    cvAnalysis: { skills: [], keywords: [] }
  };
  const roboticsJob = job({
    _id: 'job-robotics',
    title: 'Asistente de robótica',
    description: 'Apoyo en diseño de robots, sensores y sistemas autónomos.',
    category: 'Ingeniería de Robótica',
    requiredSkills: [], preferredSkills: [], experienceRequired: 0
  });
  const unrelated = job({
    _id: 'job-finance-unrelated',
    title: 'Asistente contable',
    description: 'Conciliaciones y registros contables.',
    category: 'Finanzas',
    requiredSkills: [], preferredSkills: [], experienceRequired: 0
  });
  const results = recommendJobsForUser(candidateWithNewMajor, [unrelated, roboticsJob]);
  assert.deepEqual(results.map(item => item._id), ['job-robotics']);
});

test('mantiene recomendaciones basadas en el perfil cuando no existe análisis ni CV', () => {
  const candidateWithoutCv = {
    profile: {
      education: 'Derecho',
      professionalAreas: ['Derecho'],
      professionalSummary: 'Revisión de contratos y asesoría jurídica.',
      experience: 0, skills: [], projects: [], certifications: [], location: '', modality: ''
    }
  };
  const legalJob = job({
    _id: 'job-no-cv-legal',
    title: 'Practicante legal',
    description: 'Apoyo en revisión de contratos y documentación jurídica.',
    category: 'Derecho',
    requiredSkills: [], preferredSkills: [], experienceRequired: 0
  });
  assert.deepEqual(recommendJobsForUser(candidateWithoutCv, [legalJob]).map(item => item._id), ['job-no-cv-legal']);
});
