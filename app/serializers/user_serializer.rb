class UserSerializer < ActiveModel::Serializer
  attributes :id, :email, :balance, :created_at
end
