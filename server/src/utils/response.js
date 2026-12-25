function sendSuccess(res, data = null, { status = 200, message = null, meta = null } = {}) {
  const payload = { success: true };
  if (message) payload.message = message;
  if (data !== null && data !== undefined) payload.data = data;
  if (meta) payload.meta = meta;
  return res.status(status).json(payload);
}

function sendCreated(res, data, message = null) {
  return sendSuccess(res, data, { status: 201, message });
}

function sendNoContent(res) {
  return res.status(204).send();
}

module.exports = {
  sendSuccess,
  sendCreated,
  sendNoContent,
};
