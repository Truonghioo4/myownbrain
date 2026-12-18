# Extract Wisdom Skill

Extract insights, wisdom, and key takeaways from any content — URLs, files, or raw text.

Based on Daniel Miessler's Fabric framework `extract_wisdom` pattern.

## Input Types

- URL: Fetch article via WebFetch (fallback: WebSearch + WebFetch from alternative sources)
- File path: Read any text file (.txt, .md, .json, .html, transcript files, etc.)
- Raw text: Pasted directly as argument
- No argument: Ask user what content to extract from

## Workflow

1. Determine input type (URL, file path, or raw text)
2. Fetch/read content:
   - URL: Use WebFetch first. If 403/blocked, use WebSearch to find the article title + alternative sources, then WebFetch those
   - File: Use Read tool
   - Raw text: Use directly
3. Extract wisdom using the output format below
4. Save output vào brain (MyOwnBrain):
   - Mặc định lưu tại `50-learning/YYYY-MM-DD-<slug>.md`
   - Nếu user chỉ định path con thì vẫn phải nằm dưới `50-learning/`
   - Sau khi lưu file: commit riêng đúng file đó bằng `/brain-commit` — **không tự push**, push
     là cổng riêng (skill `rules` §3)
5. Check if content relates to Shopify, ecommerce, or app của chủ brain — if yes, also note relevance for user

## Output Format

Save as markdown file with these sections:

```
# <Title> — Extract Wisdom

Source: <url or file path>
Date: <article date>
Extracted: <today>

---

## SUMMARY
Brief overview in 50 words or less.

## IDEAS
- Each bullet exactly 15 words
- Extract at least 20 ideas, up to 50
- No two bullets start with the same opening words

## QUOTES
- Exact quote text from the content, each 15 words
- 10-30 quotes

## FACTS
- Interesting facts about the world mentioned in the content
- 10-30 facts with specific numbers/data when available

## REFERENCES
- Books, articles, people, companies, and sources mentioned

## RECOMMENDATIONS
- Actionable advice, each exactly 15 words
- At least 10 recommendations
```

## Rules

- Only output markdown, no warnings or meta-commentary
- Use bulleted lists, not numbered
- Do not repeat ideas, quotes, facts, or recommendations across sections
- Write in the same language as the source content (English article = English output)
- If content is relevant to ecommerce/Shopify, explicitly flag it at the top

## Optional Arguments

- `--output <path>`: Save to custom path, nhưng path phải nằm dưới `50-learning/`
- Any text after URL/path: Additional instructions (e.g., "focus on pricing strategy")
