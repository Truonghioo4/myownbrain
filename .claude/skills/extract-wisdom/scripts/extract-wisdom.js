#!/usr/bin/env node

import fs from 'fs';
import os from 'os';
import { spawnSync } from 'child_process';
import fetch from 'node-fetch';
import clipboardy from 'clipboardy';

const CLAUDE_BIN = process.env.CLAUDE_BIN || `${process.env.HOME}/.local/bin/claude`;

const EXTRACT_WISDOM_PROMPT = `# IDENTITY and PURPOSE

You are a wisdom extraction service for text content. You are interested in wisdom related to the purpose and meaning of life, the role of technology in the future of humanity, artificial intelligence, memes, learning, reading, books, continuous improvement, and similar topics.

Take a step back and think step-by-step about how to achieve the best possible results by following the steps below.

# STEPS

- Extract a summary of the content in 50 words or less, including who is presenting and the content being discussed into a section called SUMMARY.

- Extract the top 50 ideas from the input in a section called IDEAS:. If there are less than 50 then collect all of them. Make sure you extract at least 20.

- Extract the 15-30 most insightful and interesting quotes from the input into a section called QUOTES:. Use the exact quote text from the input.

- Extract the 15-30 most insightful and interesting valid facts about the greater world that were mentioned in the content into a section called FACTS:.

- Extract all mentions of writing, art, and other sources of inspiration mentioned by the speakers into a section called REFERENCES. This should include any and all references to something that the speaker mentioned.

- Extract the 15-30 most insightful and interesting overall (not content recommendations from EXPLORE) recommendations that can be collected from the content into a section called RECOMMENDATIONS.

# OUTPUT INSTRUCTIONS

- Only output Markdown.
- Write the IDEAS bullets as exactly 15 words.
- Write the RECOMMENDATIONS bullets as exactly 15 words.
- Write the QUOTES bullets as exactly 15 words.
- Extract at least 25 IDEAS from the content.
- Extract at least 10 RECOMMENDATIONS from the content.
- Do not give warnings or notes; only output the requested sections.
- You use bulleted lists for output, not numbered lists.
- Do not repeat ideas, quotes, facts, or recommendations.
- Do not start items with the same opening words.

# INPUT:

INPUT:`;

function extractViaClaude(text) {
  // Use the calling agent's DEFAULT model (no --model pin) via Claude Code CLI — no external API.
  // Instructions → --append-system-prompt; content → stdin. Run from a neutral cwd so the repo
  // CLAUDE.md (RECAP/footer mandate) doesn't pollute the wisdom output.
  const sys = EXTRACT_WISDOM_PROMPT + "\n\nReply DIRECTLY with only the requested markdown sections. Do not use any tools, no preamble, no RECAP/footer.";
  // No tools at all: the input is untrusted (fetched article / pasted text), so a prompt
  // injection must not be able to reach the shell. `--allowed-tools ''` denies everything —
  // do NOT swap this back to `--permission-mode bypassPermissions`, which would auto-approve.
  const res = spawnSync(CLAUDE_BIN, ['-p', '--append-system-prompt', sys, '--allowed-tools', ''], {
    input: text,
    cwd: os.tmpdir(),
    encoding: 'utf8',
    maxBuffer: 64 * 1024 * 1024,
    env: process.env,
  });
  if (res.status !== 0) {
    throw new Error(`claude CLI exit ${res.status}: ${(res.stderr || '').slice(0, 500)}`);
  }
  return (res.stdout || '').trim();
}

async function fetchUrl(url) {
  try {
    const response = await fetch(url);
    if (!response.ok) {
      throw new Error(`HTTP error! status: ${response.status}`);
    }
    const html = await response.text();

    // Basic HTML to text conversion
    const text = html
      .replace(/<script[^>]*>.*?<\/script>/gis, '')
      .replace(/<style[^>]*>.*?<\/style>/gis, '')
      .replace(/<[^>]+>/g, ' ')
      .replace(/\s+/g, ' ')
      .trim();

    return text;
  } catch (error) {
    throw new Error(`Failed to fetch URL: ${error.message}`);
  }
}

async function readFile(filePath) {
  try {
    return fs.readFileSync(filePath, 'utf8');
  } catch (error) {
    throw new Error(`Failed to read file: ${error.message}`);
  }
}

async function main() {
  const args = process.argv.slice(2);

  if (args.length === 0 || args.includes('--help')) {
    console.log(`
Usage: node extract-wisdom.js [input] [options]

Arguments:
  input              File path or URL to extract wisdom from
  --clipboard        Read input from clipboard
  --output <file>    Save output to file instead of console

Examples:
  node extract-wisdom.js article.txt
  node extract-wisdom.js https://example.com/article
  node extract-wisdom.js --clipboard --output wisdom.md
`);
    process.exit(0);
  }

  let input = '';
  let outputFile = '';

  // Parse arguments
  for (let i = 0; i < args.length; i++) {
    if (args[i] === '--clipboard') {
      input = 'clipboard';
    } else if (args[i] === '--output') {
      outputFile = args[i + 1];
      i++; // Skip next argument
    } else if (!input) {
      input = args[i];
    }
  }

  try {
    let text = '';

    if (input === 'clipboard') {
      console.log('Reading from clipboard...');
      text = clipboardy.readSync();
    } else if (input.startsWith('http://') || input.startsWith('https://')) {
      console.log(`Fetching content from ${input}...`);
      text = await fetchUrl(input);
    } else {
      console.log(`Reading file ${input}...`);
      text = await readFile(input);
    }

    if (!text.trim()) {
      console.error('No content found to process');
      process.exit(1);
    }

    console.log('Extracting wisdom (default model via claude CLI)...');
    const wisdom = extractViaClaude(text);

    if (outputFile) {
      fs.writeFileSync(outputFile, wisdom);
      console.log(`Wisdom extracted and saved to ${outputFile}`);
    } else {
      console.log('\n' + wisdom);
    }

  } catch (error) {
    console.error('Error:', error.message);
    process.exit(1);
  }
}

main().catch(console.error);