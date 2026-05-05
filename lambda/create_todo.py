import json
import boto3
import uuid
import logging
import os
from datetime import datetime

logger = logging.getLogger()
logger.setLevel(logging.INFO)

dynamodb = boto3.resource('dynamodb')
table = dynamodb.Table(os.environ.get('DYNAMODB_TABLE', 'serverless-todos'))

def lambda_handler(event, context):
    try:
        body = json.loads(event['body'])
        title = body.get('title')
        
        if not title or not title.strip():
            return {
                'statusCode': 400,
                'headers': {'Content-Type': 'application/json', 'Access-Control-Allow-Origin': '*'},
                'body': json.dumps({'success': False, 'error': 'Title is required'})
            }
        
        todo_id = str(uuid.uuid4())
        now = datetime.utcnow().isoformat()
        
        item = {
            'id': todo_id,
            'title': title.strip(),
            'completed': False,
            'createdAt': now,
            'updatedAt': now
        }
        
        table.put_item(Item=item)
        logger.info(f'Created todo: {todo_id}')
        
        return {
            'statusCode': 201,
            'headers': {'Content-Type': 'application/json', 'Access-Control-Allow-Origin': '*'},
            'body': json.dumps({'success': True, 'data': item})
        }
    except Exception as e:
        logger.error(f'Error: {str(e)}', exc_info=True)
        return {
            'statusCode': 500,
            'headers': {'Content-Type': 'application/json'},
            'body': json.dumps({'success': False, 'error': 'Internal server error'})
        }
