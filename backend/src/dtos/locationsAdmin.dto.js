'use strict';

const { text } = require('./validators');

const UNIT_TYPES = ['markaz', 'qism', 'city'];

function optionalName(body, errors, field = 'nameAr', max = 80) {
  if (body[field] === undefined) return undefined;
  const result = text(body[field], { field, max });
  if (result.error) {
    errors.push(result.error);
    return undefined;
  }
  return result.value;
}

/** Body of POST /admin/governorates. */
function createGovernorate(body) {
  const errors = [];
  const value = {};
  const nameAr = optionalName(body, errors);
  if (nameAr === undefined) errors.push({ field: 'nameAr', message: 'is required' });
  else value.nameAr = nameAr;
  const nameEn = optionalName(body, errors, 'nameEn');
  if (nameEn === undefined) errors.push({ field: 'nameEn', message: 'is required' });
  else value.nameEn = nameEn;
  if (body.id !== undefined) {
    const id = text(body.id, { field: 'id', max: 40 });
    if (id.error) errors.push(id.error);
    else value.id = id.value;
  }
  return { value, errors };
}

function updateGovernorate(body) {
  const errors = [];
  const value = {};
  const nameAr = optionalName(body, errors);
  if (nameAr !== undefined) value.nameAr = nameAr;
  const nameEn = optionalName(body, errors, 'nameEn');
  if (nameEn !== undefined) value.nameEn = nameEn;
  if (body.needsReview !== undefined) {
    if (typeof body.needsReview !== 'boolean') {
      errors.push({ field: 'needsReview', message: 'must be true or false' });
    } else {
      value.needsReview = body.needsReview;
    }
  }
  return { value, errors };
}

/** Body of POST /admin/centers. */
function createCenter(body) {
  const errors = [];
  const value = {};
  const nameAr = optionalName(body, errors);
  if (nameAr === undefined) errors.push({ field: 'nameAr', message: 'is required' });
  else value.nameAr = nameAr;
  const nameEn = optionalName(body, errors, 'nameEn');
  if (nameEn === undefined) errors.push({ field: 'nameEn', message: 'is required' });
  else value.nameEn = nameEn;
  const governorateId = text(body.governorateId, { field: 'governorateId', max: 40 });
  if (governorateId.error) errors.push(governorateId.error);
  else value.governorateId = governorateId.value;
  if (body.id !== undefined) {
    const id = text(body.id, { field: 'id', max: 40 });
    if (id.error) errors.push(id.error);
    else value.id = id.value;
  }
  if (body.unitType !== undefined) {
    if (!UNIT_TYPES.includes(body.unitType)) {
      errors.push({ field: 'unitType', message: `must be one of ${UNIT_TYPES.join(', ')}` });
    } else {
      value.unitType = body.unitType;
    }
  }
  return { value, errors };
}

function updateCenter(body) {
  const errors = [];
  const value = {};
  const nameAr = optionalName(body, errors);
  if (nameAr !== undefined) value.nameAr = nameAr;
  const nameEn = optionalName(body, errors, 'nameEn');
  if (nameEn !== undefined) value.nameEn = nameEn;
  if (body.governorateId !== undefined) {
    const governorateId = text(body.governorateId, { field: 'governorateId', max: 40 });
    if (governorateId.error) errors.push(governorateId.error);
    else value.governorateId = governorateId.value;
  }
  if (body.unitType !== undefined) {
    if (!UNIT_TYPES.includes(body.unitType)) {
      errors.push({ field: 'unitType', message: `must be one of ${UNIT_TYPES.join(', ')}` });
    } else {
      value.unitType = body.unitType;
    }
  }
  return { value, errors };
}

module.exports = { createGovernorate, updateGovernorate, createCenter, updateCenter };
