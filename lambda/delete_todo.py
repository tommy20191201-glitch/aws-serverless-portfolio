import json
import boto3
import logging
import os

logger = logging.getLogger()
logger.setLevel(logging.INFO)

dynamodb = boto3.resource('dynamodb')
table = dynamodb.Table(os.environ.get('DYNAMODB_TABLE', 'serverless-todos'))

def lambda_handler(event, context):
    try:
        todo_id = event['pathParameters']['id']
        
        table.delete_item(Key={'id': todo_id})
        logger.info(f'Deleted todo: {todo_id}')
        
        return {
            'statusCode': 204,
            'headers': {'Access-Control-Allow-Origin': '*'},
            'body': ''
        }
    except Exception as e:
        logger.error(f'Error: {str(e)}', exc_info=True)
        return {
            'statusCode': 500,
            'headers': {'Content-Type': 'application/json'},
            'body': json.dumps({'success': False, 'error': 'Internal server error'})
        }
