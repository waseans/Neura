# test_summary.py
from transformers import T5ForConditionalGeneration, T5Tokenizer

def summarize_text(text, max_length=60, min_length=25):
    # Load T5-small model
    model_name = "t5-small"
    tokenizer = T5Tokenizer.from_pretrained(model_name)
    model = T5ForConditionalGeneration.from_pretrained(model_name)

    # Prepend "summarize:" for T5
    input_text = "summarize: " + text
    inputs = tokenizer.encode(input_text, return_tensors="pt", max_length=512, truncation=True)

    # Generate summary
    summary_ids = model.generate(
        inputs, 
        max_length=max_length, 
        min_length=min_length, 
        length_penalty=2.0, 
        num_beams=4, 
        early_stopping=True
    )
    summary = tokenizer.decode(summary_ids[0], skip_special_tokens=True)
    return summary

def main():
    text = """
    OpenAI develops advanced AI models that can understand and generate human-like text.
    These models are used in chatbots, content creation, and natural language understanding tasks.
    The technology enables more intelligent applications across industries.
    """

    summary = summarize_text(text)
    print("Original Text:\n", text)
    print("\n--- Summary ---\n", summary)

if __name__ == "__main__":
    main()
