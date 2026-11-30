part of '../meal_image_analyzer.dart';

const Map<String, dynamic> _responseSchema = {
  'type': 'OBJECT',
  'properties': {
    'name': {'type': 'STRING'},
    'description': {'type': 'STRING'},
    'category': {'type': 'STRING'},
    'tag': {'type': 'STRING'},
    'confidencePercent': {'type': 'INTEGER'},
    'calories': {'type': 'INTEGER'},
    'proteinG': {'type': 'NUMBER'},
    'carbsG': {'type': 'NUMBER'},
    'fatG': {'type': 'NUMBER'},
    'micros': {
      'type': 'ARRAY',
      'items': {
        'type': 'OBJECT',
        'properties': {
          'name': {'type': 'STRING'},
          'value': {'type': 'STRING'},
          'note': {'type': 'STRING'},
          'badge': {'type': 'STRING'},
        },
        'required': ['name', 'value', 'note'],
      },
    },
    'healthTitle': {'type': 'STRING'},
    'healthText': {'type': 'STRING'},
    'allergies': {
      'type': 'ARRAY',
      'items': {
        'type': 'OBJECT',
        'properties': {
          'text': {'type': 'STRING'},
          'level': {
            'type': 'STRING',
            'enum': ['safe', 'warning', 'info'],
          },
        },
        'required': ['text', 'level'],
      },
    },
    'suggestions': {
      'type': 'ARRAY',
      'items': {
        'type': 'OBJECT',
        'properties': {
          'title': {'type': 'STRING'},
          'delta': {'type': 'STRING'},
          'description': {'type': 'STRING'},
        },
        'required': ['title', 'delta', 'description'],
      },
    },
  },
  'required': [
    'name',
    'description',
    'category',
    'tag',
    'confidencePercent',
    'calories',
    'proteinG',
    'carbsG',
    'fatG',
    'micros',
    'healthTitle',
    'healthText',
    'allergies',
    'suggestions',
  ],
};
