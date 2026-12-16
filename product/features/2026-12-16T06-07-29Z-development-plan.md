---
generated: "2026-12-16T06:07:29Z"
feature-list: "product/features/2026-12-16T06-05-12Z-feature-list.md"
highest-work-package: "WP-0010"
---

# Development Plan - Pipehat

## Feature dependency graph

An edge points from the feature that produces a result to the feature that uses it.

```mermaid
flowchart LR
  FR0001["FR-0001 Render the labelled view of a message"]
  FR0002["FR-0002 Display the header of a message"]
  FR0003["FR-0003 Hide the empty fields of a labelled view"]
  FR0004["FR-0004 Display the empty fields of a labelled view"]
  FR0005["FR-0005 Display the description of a coded value"]
  FR0006["FR-0006 Display the humanised time of a timestamp"]
  FR0007["FR-0007 Print the raw text of a message"]
  FR0008["FR-0008 Print the JSON of a message"]
  FR0009["FR-0009 Print the value at a path of a message"]
  FR0010["FR-0010 Select the dictionary for a message"]
  FR0011["FR-0011 Display the definition of a field"]
  FR0012["FR-0012 Display the data type of a field"]
  FR0013["FR-0013 Display the table values of a field"]
  FR0014["FR-0014 Open the browser for a message"]
  FR0015["FR-0015 Move the cursor to a segment"]
  FR0016["FR-0016 Move the cursor to a field"]
  FR0017["FR-0017 Display the components of a field"]
  FR0018["FR-0018 Underline the raw text of a cursor"]
  FR0019["FR-0019 Move the cursor to the match of a search"]
  FR0020["FR-0020 Copy the path of a cursor"]
  FR0021["FR-0021 List the differences for a pair of messages"]
  FR0022["FR-0022 Exclude the ignored fields of a comparison"]
  FR0023["FR-0023 List the conformance issues of a message"]
  FR0024["FR-0024 Display the conformance issue of a field"]
  FR0025["FR-0025 Replace the PHI values of a message"]
  FR0026["FR-0026 Compute the fake value of a PHI value"]
  FR0010 --> FR0001
  FR0001 --> FR0002
  FR0001 --> FR0003
  FR0003 --> FR0004
  FR0001 --> FR0005
  FR0010 --> FR0005
  FR0001 --> FR0006
  FR0001 --> FR0008
  FR0010 --> FR0011
  FR0010 --> FR0012
  FR0010 --> FR0013
  FR0001 --> FR0014
  FR0014 --> FR0015
  FR0014 --> FR0016
  FR0016 --> FR0017
  FR0010 --> FR0017
  FR0016 --> FR0018
  FR0014 --> FR0019
  FR0014 --> FR0020
  FR0021 --> FR0022
  FR0010 --> FR0023
  FR0023 --> FR0024
  FR0001 --> FR0024
  FR0026 --> FR0025
```

| Feature | Depends on | Result used                                    |
| ------- | ---------- | ---------------------------------------------- |
| FR-0001 | FR-0010    | the dictionary that names each field           |
| FR-0002 | FR-0001    | the labelled view that holds the header        |
| FR-0003 | FR-0001    | the labelled fields of the labelled view       |
| FR-0004 | FR-0003    | the empty fields that are hidden               |
| FR-0005 | FR-0001    | the labelled field that holds the coded value  |
| FR-0005 | FR-0010    | the tables of the dictionary                   |
| FR-0006 | FR-0001    | the labelled field that holds the timestamp    |
| FR-0008 | FR-0001    | the labelled view that is printed as JSON      |
| FR-0011 | FR-0010    | the dictionary that holds the field definition |
| FR-0012 | FR-0010    | the dictionary that holds the data type        |
| FR-0013 | FR-0010    | the dictionary that holds the table            |
| FR-0014 | FR-0001    | the labelled view that the browser displays    |
| FR-0015 | FR-0014    | the browser and its cursor                     |
| FR-0016 | FR-0014    | the browser and its cursor                     |
| FR-0017 | FR-0016    | the cursor that points at a field              |
| FR-0017 | FR-0010    | the component names of the data type           |
| FR-0018 | FR-0016    | the cursor that points at a field              |
| FR-0019 | FR-0014    | the browser and its cursor                     |
| FR-0020 | FR-0014    | the browser and its cursor                     |
| FR-0022 | FR-0021    | the differences of the comparison              |
| FR-0023 | FR-0010    | the tables of the dictionary                   |
| FR-0024 | FR-0023    | the conformance issues of the message          |
| FR-0024 | FR-0001    | the labelled field the issue is shown against  |
| FR-0025 | FR-0026    | the fake value of a PHI value                  |

FR-0007, FR-0009, FR-0010, FR-0021, and FR-0026 depend on no feature.

## Wave 1

### WP-0001 Consulting a Dictionary

1. FR-0010 Select the dictionary for a message
2. FR-0011 Display the definition of a field
3. FR-0012 Display the data type of a field
4. FR-0013 Display the table values of a field

### WP-0002 Printing a Message

1. FR-0007 Print the raw text of a message

### WP-0003 Printing a Message

1. FR-0009 Print the value at a path of a message

### WP-0004 Comparing a Message

1. FR-0021 List the differences for a pair of messages
2. FR-0022 Exclude the ignored fields of a comparison

### WP-0005 Masking a Message

1. FR-0026 Compute the fake value of a PHI value
2. FR-0025 Replace the PHI values of a message

## Wave 2

### WP-0006 Rendering a Labelled View

Waits on: WP-0001

1. FR-0001 Render the labelled view of a message
2. FR-0002 Display the header of a message
3. FR-0003 Hide the empty fields of a labelled view
4. FR-0004 Display the empty fields of a labelled view
5. FR-0005 Display the description of a coded value
6. FR-0006 Display the humanised time of a timestamp

### WP-0007 Checking a Message

Waits on: WP-0001

1. FR-0023 List the conformance issues of a message

## Wave 3

### WP-0008 Printing a Message

Waits on: WP-0006

1. FR-0008 Print the JSON of a message

### WP-0009 Browsing a Message

Waits on: WP-0001, WP-0006

1. FR-0014 Open the browser for a message
2. FR-0015 Move the cursor to a segment
3. FR-0016 Move the cursor to a field
4. FR-0017 Display the components of a field
5. FR-0018 Underline the raw text of a cursor
6. FR-0019 Move the cursor to the match of a search
7. FR-0020 Copy the path of a cursor

### WP-0010 Checking a Message

Waits on: WP-0006, WP-0007

1. FR-0024 Display the conformance issue of a field
