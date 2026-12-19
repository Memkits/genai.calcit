import assert from "node:assert/strict";
import { HttpResponse } from "@google/genai";
import * as core from "../js-out/calcit.core.mjs";
import { models_count_tokens_$x_, normalize_count_tokens } from "../js-out/genai.sdk.mjs";
import { response_json } from "../js-out/js-ffi.shared.mjs";

const field = (value, name) => value[name];
const some = (value) => {
  assert.equal(value.tag, "some");
  return value.fields[0];
};

const response = new Response('{"ok":true}', {
  status: 201,
  headers: { "content-type": "application/json" },
});
const original = new HttpResponse(response);
const result = normalize_count_tokens({ totalTokens: 0, sdkHttpResponse: original });
const http = some(field(result, "sdkHttpResponse"));
assert.equal(http.tag, "host");
assert.equal(http.fields[0], original);
assert.equal(http.fields[1], response);
assert.equal(http.fields[1].status, 201);
assert.equal(http.fields[1].headers.get("content-type"), "application/json");
const body = await response_json(http.fields[1]);
assert.equal(body.tag, "ok");
assert.deepEqual(body.fields[0], { ok: true });
assert.equal(some(field(result, "totalTokens")), 0);
assert.equal(field(normalize_count_tokens({}), "sdkHttpResponse").tag, "none");
assert.throws(() => normalize_count_tokens({ sdkHttpResponse: {} }));

const legacyHttp = core._$n__$M_(core.newTag("headers"), core._$n__$M_());
const legacyInput = core._$n__$M_(
  core.newTag("totalTokens"), 3,
  core.newTag("sdkHttpResponse"), legacyHttp,
);
const legacy = normalize_count_tokens(legacyInput);
const legacyResult = some(field(legacy, "sdkHttpResponse"));
assert.equal(legacyResult.tag, "legacy");
assert.equal(core._$n__$e_(legacyResult.fields[0], legacyHttp), true);
assert.equal(some(field(legacy, "totalTokens")), 3);
const stringKeys = core._$n__$M_(core.newTag("sdkHttpResponse"), core._$n__$M_("future", 42));
const normalizedLegacy = some(field(normalize_count_tokens(stringKeys), "sdkHttpResponse"));
assert.equal(normalizedLegacy.tag, "legacy");
assert.equal(core._$n__$e_(normalizedLegacy.fields[0], core._$n__$M_(core.newTag("future"), 42)), true);
const none = core._PCT__$o__$o_(core.Option, core.newTag("none"));
let request;
const client = { models: { async countTokens(value) { request = value; return { totalTokens: 7, sdkHttpResponse: original }; } } };
const counted = await models_count_tokens_$x_(client, "fixture-model", "hello", none);
assert.equal(request.model, "fixture-model");
assert.equal(request.contents, "hello");
assert.equal(some(field(counted, "totalTokens")), 7);
assert.equal(some(field(counted, "sdkHttpResponse")).fields[0], original);
await assert.rejects(models_count_tokens_$x_({ models: { countTokens: () => Promise.reject(new Error("count offline")) } }, "fixture-model", "hello", none), /count offline/);
console.log("CountTokens HTTP response and legacy map passed");
