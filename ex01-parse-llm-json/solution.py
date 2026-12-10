"""Exercise 01: parse and validate the JSON an LLM returned.

Implement parse_llm_output(raw: str) -> dict.

The model was asked to classify a banking support ticket and answer ONLY with
JSON like: {"category": "fraud", "confidence": 0.92, "needs_human": true}

Real models misbehave. Your function must:
  1. Extract the JSON object even when it is wrapped in ```json ... ``` fences
     or surrounded by extra text ("Sure! Here is the result: {...} Hope it helps").
  2. Validate the schema:
       - "category": str, one of ALLOWED_CATEGORIES
       - "confidence": int or float (not bool), 0 <= confidence <= 1
       - "needs_human": bool
     Extra keys are ignored (not returned).
  3. Business rule: if confidence < 0.7, needs_human must be forced to True.
  4. On any failure raise LLMOutputError with a clear message.

Return a dict with exactly the three keys.
"""
import  json
import re
import math
ALLOWED_CATEGORIES = {"fraud", "card_block", "transfer_issue", "account_info", "other"}
ALLOWED_KEYS = {"category", "confidence", "needs_human"}

class LLMOutputError(ValueError):
    pass



def llm_data(raw: str) -> dict:
	json_clean = ""
	init = raw.find("{")
	result = ()
	while init != 0:
		try:
			result = json.JSONDecoder().raw_decode(raw, init)
			print(result)
			break
		except:
			print("Output llm error, there are more dicts.")
			new_init = raw.find("{", init + 1)
			init = new_init if new_init != init else 0
	print(result)
	if not result:
		raise LLMOutputError("Output model does not match.")
	return _validate_allowed_keys(result[0])


def _validate_categories(data):
	if data["category"] not in ALLOWED_CATEGORIES:
		raise LLMOutputError("Category is not in expected categories")

def _validate_confidence(data):
	confidence = data["confidence"]
	if type(confidence) not in (int, float):
		raise LLMOutputError("confidence is not a valid type")
	if confidence < 0 or confidence > 1:
		raise LLMOutputError("confidence is out of range")
	return confidence


def _validate_needs_human(data):

	needs_human = data["needs_human"]
	if type(needs_human) is not bool:
		raise LLMOutputError("needs_human is not a valid type")
	return True if data["confidence"] < 0.7 else needs_human

def _validate_allowed_keys(data):
	data_keys = set(data.keys())
	if ALLOWED_KEYS & data_keys == ALLOWED_KEYS:
		return { key:data[key] for key in ALLOWED_KEYS }

	raise LLMOutputError("Bad output model, json missign keys")


def parse_llm_output(raw: str) -> dict:
	llms_data = llm_data(raw)
	_validate_categories(llms_data)
	confidence = _validate_confidence(llms_data)
	llms_data["confidence"] = confidence
	needs_human = _validate_needs_human(llms_data)
	llms_data["needs_human"] = needs_human
	return llms_data
