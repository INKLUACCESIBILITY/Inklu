const mongoose = require('mongoose');

const ReportSchema = new mongoose.Schema({
  reporterId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  jobId: { type: mongoose.Schema.Types.ObjectId, ref: 'Job', required: true },
  reason: { type: String, required: true, trim: true, maxlength: 120, enum: ['Información falsa', 'Empresa sospechosa o posible fraude', 'Discriminación', 'Accesibilidad indicada no disponible', 'Requisitos discriminatorios', 'Salario o beneficios engañosos', 'Oferta duplicada', 'Contenido inapropiado', 'Otro'] },
  details: { type: String, trim: true, maxlength: 1500, default: '' },
  status: { type: String, enum: ['open', 'reviewing', 'resolved', 'dismissed'], default: 'open', index: true },
  resolutionDecision: { type: String, enum: ['valid', 'not_applicable'], default: null },
  resolutionAction: { type: String, enum: ['none', 'job_removed'], default: 'none' },
  resolutionNote: { type: String, trim: true, maxlength: 1500, default: '' },
  resolvedBy: { type: mongoose.Schema.Types.ObjectId, ref: 'User', default: null },
  resolvedAt: { type: Date, default: null }
}, { timestamps: true });

ReportSchema.index({ reporterId: 1, jobId: 1 }, { unique: true });
ReportSchema.index({ status: 1, createdAt: -1 });
module.exports = mongoose.model('Report', ReportSchema);
