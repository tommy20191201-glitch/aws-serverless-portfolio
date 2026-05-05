import json
import boto3
import logging
import os
from datetime import datetime

logger = logging.getLogger()
logger.setLevel(logging.INFO)

dynamodb = boto3.resource('dynamodb')
table = dynamodb.Table(os.environ.get('DYNAMODB_TABLE', 'serverless-todos'))

def lambda_handler(event, context):
    try:
        todo_id = event['pathParameters']['id']
        body = json.loads(event['body'])
        
        update_expr = 'SET updatedAt = :updatedAt'
        expr_values = {':updatedAt': datetime.utcnow().isoformat()}
        
        if 'title' in body:
            update_expr += ', title = :title'
            expr_values[':title'] = body['title']
        
        if 'completed' in body:
            update_expr += ', completed = :completed'
            expr_values[':completed'] = body['completed']
        
        response = table.update_item(
            Key={'id': todo_id},
            UpdateExpression=update_expr,
            ExpressionAttributeValues=expr_values,
            ReturnValues='ALL_NEW'
        )
        
        return {
            'statusCode': 200,
            'headers': {'Content-Type': 'application/json', 'Access-Control-Allow-Origin': '*'},
            'body': json.dumps({'success': True, 'data': response['Attributes']})
        }
    except Exception as e:
        logger.error(f'Error: {str(e)}', exc_info=True)
        return {
            'statusCode': 500,
            'headers': {'Content-Type': 'application/json'},
            'body': json.dumps({'success': False, 'error': 'Internal server error'})
        }
