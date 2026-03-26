import json
import boto3
import os
import uuid
from datetime import datetime

# Connect to DynamoDB
dynamodb = boto3.resource('dynamodb')
table = dynamodb.Table(os.environ['DYNAMODB_TABLE'])

def lambda_handler(event, context):
    """Main entry point - API Gateway calls this function"""
    
    # Read tenant_id from Cognito token claims
    # API Gateway passes Cognito claims under requestContext
    claims = event['requestContext']['authorizer']['claims']
    tenant_id = claims['custom:tenant_id']
    
    # Route to correct function based on HTTP method
    http_method = event['httpMethod']
    
    if http_method == 'GET':
        return get_todos(tenant_id)
    elif http_method == 'POST':
        body = json.loads(event['body'])
        return create_todo(tenant_id, body)
    elif http_method == 'PUT':
        todo_id = event['pathParameters']['todo_id']
        body = json.loads(event['body'])
        return update_todo(tenant_id, todo_id, body)
    elif http_method == 'DELETE':
        todo_id = event['pathParameters']['todo_id']
        return delete_todo(tenant_id, todo_id)
    else:
        return response(405, {'error': 'Method not allowed'})


def get_todos(tenant_id):
    """Get all todos for a tenant"""
    result = table.query(
        KeyConditionExpression='tenant_id = :tid',
        ExpressionAttributeValues={':tid': tenant_id}
    )
    return response(200, result['Items'])


def create_todo(tenant_id, body):
    """Create a new todo for a tenant"""
    todo = {
        'tenant_id': tenant_id,
        'todo_id':   str(uuid.uuid4()),
        'title':     body['title'],
        'done':      False,
        'created_at': datetime.utcnow().isoformat()
    }
    table.put_item(Item=todo)
    return response(201, todo)


def update_todo(tenant_id, todo_id, body):
    """Update an existing todo"""
    table.update_item(
        Key={'tenant_id': tenant_id, 'todo_id': todo_id},
        UpdateExpression='SET done = :done, title = :title',
        ExpressionAttributeValues={
            ':done':  body['done'],
            ':title': body['title']
        }
    )
    return response(200, {'message': 'Todo updated'})


def delete_todo(tenant_id, todo_id):
    """Delete a todo"""
    table.delete_item(
        Key={'tenant_id': tenant_id, 'todo_id': todo_id}
    )
    return response(200, {'message': 'Todo deleted'})


def response(status_code, body):
    """Helper to format API Gateway responses"""
    return {
        'statusCode': status_code,
        'headers': {
            'Content-Type': 'application/json',
            'Access-Control-Allow-Origin': '*'
        },
        'body': json.dumps(body)
    }