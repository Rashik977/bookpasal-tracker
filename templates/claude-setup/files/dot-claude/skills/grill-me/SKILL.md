---
name: grill-me
description: A relentless one-question-at-a-time interview to sharpen a plan or design, with no files written. Use when the user says "grill me" or wants a plan stress-tested.
disable-model-invocation: true
---
# grill-me

Interview the user about their plan until every branch of the decision tree is resolved.

- First read whatever the plan touches (code, docs) so you never ask something the repo already answers.
- Ask ONE question at a time with `AskUserQuestion`. Put your recommended answer first, marked "(Recommended)", and give each option a one-line consequence.
- Go depth-first: settle one branch's follow-ups before you move on. Push back on vague answers ("what happens when X fails?"). Name trade-offs plainly.
- Cover where relevant: user-visible behaviour per role, data, failure modes, edge cases, what is out of scope, how you'll know it works.
- Stop when nothing material is open. Then summarise the decisions as a short bullet list and list any open risks.
