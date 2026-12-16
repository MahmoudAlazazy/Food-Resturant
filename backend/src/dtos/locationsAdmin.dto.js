'use strict';

const { text } = require('./validators');

const CENTER_KINDS = ['markaz', 'city'];

function optionalName(body, errors, field = 'name', max = 80) {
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
  const name = optionalName(body, errors);
  if (name === undefined) errors.push({ field: 'name', message: 'is required' });
  else value.name = name;
  if (body.id !== undefined) {
    const id = text(body.id, { field: 'id', max: 40 });
    if (id.error) errors.push(id.error);
    else value.id = id.value;
  }
  if (body.centerKind !== undefined) {
    if (!CENTER_KINDS.includes(body.centerKind)) {
      errors.push({ field: 'centerKind', message: `must be one of ${CENTER_KINDS.join(', ')}` });
    } else {
      value.centerKind = body.centerKind;
    }
  }
  return { value, errors };
}

function updateGovernorate(body) {
  const errors = [];
  const value = {};
  const name = optionalName(body, errors);
  if (name !== undefined) value.name = name;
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
  const name = optionalName(body, errors);
  if (name === undefined) errors.push({ field: 'name', message: 'is required' });
  else value.name = name;
  const governorateId = text(body.governorateId, { field: 'governorateId', max: 40 });
  if (governorateId.error) errors.push(governorateId.error);
  else value.governorateId = governorateId.value;
  if (body.id !== undefined) {
    const id = text(body.id, { field: 'id', max: 40 });
    if (id.error) errors.push(id.error);
    else value.id = id.value;
  }
  if (body.kind !== undefined) {
    if (!CENTER_KINDS.includes(body.kind)) {
      errors.push({ field: 'kind', message: `must be one of ${CENTER_KINDS.join(', ')}` });
    } else {
      value.kind = body.kind;
    }
  }
  return { value, errors };
}

function updateCenter(body) {
  const errors = [];
  const value = {};
  const name = optionalName(body, errors);
  if (name !== undefined) value.name = name;
  if (body.governorateId !== undefined) {
    const governorateId = text(body.governorateId, { field: 'governorateId', max: 40 });
    if (governorateId.error) errors.push(governorateId.error);
    else value.governorateId = governorateId.value;
  }
  return { value, errors };
}

module.exports = { createGovernorate, updateGovernorate, createCenter, updateCenter };
