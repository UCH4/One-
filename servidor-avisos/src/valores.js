// Firestore manda cada valor con su tipo: { stringValue: "x" }. Esto lo pasa a JavaScript común.
export function valor(v) {
  if (v === undefined || v === null) return null;
  if ('stringValue' in v) return v.stringValue;
  if ('integerValue' in v) return Number(v.integerValue);
  if ('doubleValue' in v) return v.doubleValue;
  if ('booleanValue' in v) return v.booleanValue;
  if ('nullValue' in v) return null;
  if ('timestampValue' in v) return v.timestampValue;
  if ('arrayValue' in v) return (v.arrayValue.values ?? []).map(valor);
  if ('mapValue' in v) return campos(v.mapValue.fields);
  return null;
}

export const campos = (fields) => Object.fromEntries(Object.entries(fields ?? {}).map(([k, v]) => [k, valor(v)]));
